import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../../../providers/dashboard_provider.dart';
import '../data/supplier_listing_batch_api.dart';
import '../model/supplier_listing_batch_model.dart';

const _supplierCurrencyCode = 'BDT';

class SupplierListingBatchItemFormArgs {
  final String lotId;
  final SupplierListingBatchItem? item;

  const SupplierListingBatchItemFormArgs({required this.lotId, this.item});
}

class SupplierListingBatchItemFormScreen extends StatefulWidget {
  final String lotId;
  final SupplierListingBatchItem? item;

  const SupplierListingBatchItemFormScreen({
    super.key,
    required this.lotId,
    this.item,
  });

  @override
  State<SupplierListingBatchItemFormScreen> createState() =>
      _SupplierListingBatchItemFormScreenState();
}

class _SupplierListingBatchItemFormScreenState
    extends State<SupplierListingBatchItemFormScreen> {
  final _productName = TextEditingController();
  final _description = TextEditingController();
  final _categorySuggestion = TextEditingController();
  final _brandSuggestion = TextEditingController();
  final _supplierNote = TextEditingController();
  final _variants = <_BatchItemVariantDraft>[];
  String? _categoryId;
  String? _brandId;
  bool _isSaving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item == null) {
      _variants.add(_BatchItemVariantDraft());
      return;
    }
    _productName.text = item.name;
    _description.text = item.description;
    _categoryId = item.categoryId.isEmpty ? null : item.categoryId;
    _categorySuggestion.text = item.categorySuggestion;
    _brandId = item.brandId.isEmpty ? null : item.brandId;
    _brandSuggestion.text = item.brandSuggestion;
    _supplierNote.text = item.supplierNote;
    _variants.addAll(item.variants.map(_BatchItemVariantDraft.fromModel));
    if (_variants.isEmpty) _variants.add(_BatchItemVariantDraft());
  }

  @override
  void dispose() {
    _productName.dispose();
    _description.dispose();
    _categorySuggestion.dispose();
    _brandSuggestion.dispose();
    _supplierNote.dispose();
    for (final variant in _variants) {
      variant.dispose();
    }
    super.dispose();
  }

  void _addVariant() {
    setState(() => _variants.add(_BatchItemVariantDraft()));
  }

  void _removeVariant(int index) {
    if (_variants.length == 1) return;
    setState(() => _variants.removeAt(index).dispose());
  }

  Future<void> _pickExpectedAvailability(int index) async {
    final controller = _variants[index].expectedAvailabilityAt;
    final parsed = DateTime.tryParse(controller.text.trim())?.toLocal();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: parsed ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: parsed == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(parsed),
    );
    if (time == null || !mounted) return;
    controller.text = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    ).toUtc().toIso8601String();
  }

  String? _validate() {
    if (widget.lotId.isEmpty) return 'supplier_batch_missing_id'.tr;
    if (_productName.text.trim().isEmpty) {
      return 'supplier_batch_item_name_required'.tr;
    }
    if (_variants.isEmpty) return 'supplier_batch_item_variant_required'.tr;

    for (var index = 0; index < _variants.length; index++) {
      final variant = _variants[index];
      if (variant.label.text.trim().isEmpty) {
        return 'supplier_batch_item_variant_required'.trParams({
          'count': '${index + 1}',
        });
      }
      final rate = double.tryParse(variant.rate.text.trim());
      if (rate == null || !rate.isFinite || rate <= 0) {
        return 'supplier_batch_item_rate_invalid'.trParams({
          'count': '${index + 1}',
        });
      }
      for (final field in variant.integerFields.entries) {
        final value = int.tryParse(field.value.text.trim());
        if (value == null || value < 0) {
          return 'supplier_batch_item_integer_invalid'.trParams({
            'field': field.key.tr,
            'count': '${index + 1}',
          });
        }
      }
      for (final field in variant.decimalFields.entries) {
        final value = double.tryParse(field.value.text.trim());
        if (value == null || !value.isFinite || value <= 0) {
          return 'supplier_batch_item_number_invalid'.trParams({
            'field': field.key.tr,
            'count': '${index + 1}',
          });
        }
      }
      final availability = variant.expectedAvailabilityAt.text.trim();
      if (availability.isNotEmpty && DateTime.tryParse(availability) == null) {
        return 'supplier_batch_item_date_invalid'.tr;
      }
    }
    if (_isEditing && widget.item!.id.isEmpty) {
      return 'supplier_batch_item_id_missing'.tr;
    }
    return null;
  }

  Map<String, dynamic> _payload() => {
    'product_name': _productName.text.trim(),
    'description': _description.text.trim(),
    'category_id': _emptyToNull(_categoryId),
    'category_suggestion': _categorySuggestion.text.trim(),
    'brand_id': _emptyToNull(_brandId),
    'brand_suggestion': _brandSuggestion.text.trim(),
    'supplier_note': _supplierNote.text.trim(),
    'items': _variants.map((variant) => variant.toJson()).toList(),
  };

  String? _emptyToNull(String? value) =>
      value == null || value.isEmpty ? null : value;

  Future<void> _save() async {
    if (_isSaving) return;
    final validationError = _validate();
    if (validationError != null) {
      ToastUtil.showErrorMessage(validationError);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = _payload();
      if (_isEditing) {
        await SupplierListingBatchApi.instance.updateBatchItem(
          widget.lotId,
          widget.item!.id,
          payload,
        );
      } else {
        await SupplierListingBatchApi.instance.addBatchItem(
          widget.lotId,
          payload,
        );
      }
      if (!mounted) return;
      ToastUtil.showSuccessMessage(
        _isEditing
            ? 'supplier_batch_item_updated'.tr
            : 'supplier_batch_item_added'.tr,
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final catalogOptions = provider.catalogResponseModel?.options;
    final productOptions = provider.myProductResponse?.options;
    final categories = _mergeOptions([
      for (final option in catalogOptions?.categories ?? const [])
        (option.value ?? '', option.label ?? ''),
      for (final option in productOptions?.categories ?? const [])
        (option.value ?? '', option.label ?? ''),
    ]);
    final brands = _mergeOptions([
      for (final option in catalogOptions?.brands ?? const [])
        (option.value ?? '', option.label ?? ''),
      for (final option in productOptions?.brands ?? const [])
        (option.value ?? '', option.label ?? ''),
    ]);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: _isEditing
                  ? 'supplier_batch_item_edit_title'.tr
                  : 'supplier_batch_item_add_title'.tr,
              subtitle: 'supplier_batch_item_form_subtitle'.tr,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BatchFormSection(
                        title: 'supplier_listing_product'.tr,
                        icon: Icons.inventory_2_outlined,
                        children: [
                          _BatchFormField(
                            label: 'supplier_listing_product_name'.tr,
                            controller: _productName,
                            requiredField: true,
                          ),
                          _BatchFormField(
                            label: 'supplier_listing_description'.tr,
                            controller: _description,
                            maxLines: 3,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _BatchFormDropdown(
                                  label: 'supplier_listing_category'.tr,
                                  value: _categoryId,
                                  options: categories,
                                  onChanged: (value) =>
                                      setState(() => _categoryId = value),
                                ),
                              ),
                              UIHelper.horizontalSpace(10.w),
                              Expanded(
                                child: _BatchFormField(
                                  label:
                                      'supplier_listing_category_suggestion'.tr,
                                  controller: _categorySuggestion,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _BatchFormDropdown(
                                  label: 'supplier_listing_brand'.tr,
                                  value: _brandId,
                                  options: brands,
                                  onChanged: (value) =>
                                      setState(() => _brandId = value),
                                ),
                              ),
                              UIHelper.horizontalSpace(10.w),
                              Expanded(
                                child: _BatchFormField(
                                  label: 'supplier_listing_brand_suggestion'.tr,
                                  controller: _brandSuggestion,
                                ),
                              ),
                            ],
                          ),
                          _BatchFormField(
                            label: 'supplier_listing_note'.tr,
                            controller: _supplierNote,
                            maxLines: 2,
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(14.h),
                      for (
                        var index = 0;
                        index < _variants.length;
                        index++
                      ) ...[
                        _BatchVariantSection(
                          index: index,
                          variant: _variants[index],
                          canRemove: _variants.length > 1,
                          onRemove: () => _removeVariant(index),
                          onSupplyModeChanged: (value) => setState(
                            () => _variants[index].supplyMode = value,
                          ),
                          onPickExpectedAvailability: () =>
                              _pickExpectedAvailability(index),
                          onShipsByBoxChanged: (value) => setState(
                            () => _variants[index].shipsByBox = value,
                          ),
                          onFragileChanged: (value) => setState(
                            () => _variants[index].isFragile = value,
                          ),
                        ),
                        UIHelper.verticalSpace(14.h),
                      ],
                      OutlinedButton.icon(
                        onPressed: _addVariant,
                        icon: const Icon(Icons.add_rounded),
                        label: Text('supplier_listing_add_variation'.tr),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryOrange,
                          minimumSize: Size.fromHeight(46.h),
                          side: BorderSide(
                            color: primaryOrange.withValues(alpha: 0.55),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
            child: SizedBox(
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        _isEditing ? Icons.save_outlined : Icons.add_rounded,
                        size: 18.sp,
                      ),
                label: Text(
                  _isEditing
                      ? 'supplier_batch_item_save_changes'.tr
                      : 'supplier_batch_item_add_button'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: primaryOrange.withValues(alpha: 0.5),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<(String, String)> _mergeOptions(Iterable<(String, String)> values) {
  final options = <String, String>{};
  for (final (id, label) in values) {
    if (id.isNotEmpty) options.putIfAbsent(id, () => label);
  }
  return [for (final entry in options.entries) (entry.key, entry.value)];
}

class _BatchItemVariantDraft {
  final String id;
  final TextEditingController label;
  final TextEditingController sku;
  final TextEditingController rate;
  final TextEditingController available;
  final TextEditingController minimum;
  final TextEditingController leadTime;
  final TextEditingController expectedAvailabilityAt;
  final TextEditingController capacity;
  final TextEditingController warranty;
  final TextEditingController returns;
  final TextEditingController netWeight;
  final TextEditingController shippingWeight;
  final TextEditingController length;
  final TextEditingController width;
  final TextEditingController height;
  final TextEditingController piecesPerBox;
  final TextEditingController boxWeight;
  final TextEditingController boxLength;
  final TextEditingController boxWidth;
  final TextEditingController boxHeight;
  String supplyMode;
  bool shipsByBox;
  bool isFragile;

  _BatchItemVariantDraft()
    : id = '',
      label = TextEditingController(),
      sku = TextEditingController(),
      rate = TextEditingController(),
      available = TextEditingController(text: '0'),
      minimum = TextEditingController(text: '1'),
      leadTime = TextEditingController(text: '0'),
      expectedAvailabilityAt = TextEditingController(),
      capacity = TextEditingController(text: '0'),
      warranty = TextEditingController(),
      returns = TextEditingController(),
      netWeight = TextEditingController(text: '1'),
      shippingWeight = TextEditingController(text: '1'),
      length = TextEditingController(text: '0.01'),
      width = TextEditingController(text: '0.01'),
      height = TextEditingController(text: '0.01'),
      piecesPerBox = TextEditingController(text: '1'),
      boxWeight = TextEditingController(text: '1'),
      boxLength = TextEditingController(text: '0.01'),
      boxWidth = TextEditingController(text: '0.01'),
      boxHeight = TextEditingController(text: '0.01'),
      supplyMode = 'ready_stock',
      shipsByBox = true,
      isFragile = true;

  _BatchItemVariantDraft.fromModel(SupplierListingBatchVariant value)
    : id = value.id,
      label = TextEditingController(text: value.label),
      sku = TextEditingController(text: value.supplierSku),
      rate = TextEditingController(text: value.rate),
      available = TextEditingController(text: value.quantity),
      minimum = TextEditingController(text: value.minimumSupplyQuantity),
      leadTime = TextEditingController(text: value.leadTimeDays),
      expectedAvailabilityAt = TextEditingController(
        text: value.expectedAvailabilityAt,
      ),
      capacity = TextEditingController(text: value.fulfilmentCapacity),
      warranty = TextEditingController(text: value.warranty),
      returns = TextEditingController(text: value.returnConditions),
      netWeight = TextEditingController(text: value.proposedNetWeightGrams),
      shippingWeight = TextEditingController(
        text: value.proposedShippingWeightGrams,
      ),
      length = TextEditingController(text: value.proposedLengthCm),
      width = TextEditingController(text: value.proposedWidthCm),
      height = TextEditingController(text: value.proposedHeightCm),
      piecesPerBox = TextEditingController(text: value.proposedPiecesPerBox),
      boxWeight = TextEditingController(text: value.proposedBoxWeightGrams),
      boxLength = TextEditingController(text: value.proposedBoxLengthCm),
      boxWidth = TextEditingController(text: value.proposedBoxWidthCm),
      boxHeight = TextEditingController(text: value.proposedBoxHeightCm),
      supplyMode = value.supplyMode,
      shipsByBox = value.proposedShipsByBox,
      isFragile = value.proposedIsFragile;

  Map<String, TextEditingController> get integerFields => {
    'supplier_listing_quantity': available,
    'supplier_listing_minimum': minimum,
    'supplier_listing_lead_time': leadTime,
    'supplier_batch_fulfilment_capacity': capacity,
    'supplier_batch_net_weight': netWeight,
    'supplier_batch_shipping_weight': shippingWeight,
    'supplier_batch_pieces_per_box': piecesPerBox,
    'supplier_batch_box_weight': boxWeight,
  };

  Map<String, TextEditingController> get decimalFields => {
    'supplier_batch_length': length,
    'supplier_batch_width': width,
    'supplier_batch_height': height,
    'supplier_batch_box_length': boxLength,
    'supplier_batch_box_width': boxWidth,
    'supplier_batch_box_height': boxHeight,
  };

  Map<String, dynamic> toJson() {
    final availability = expectedAvailabilityAt.text.trim();
    final payload = <String, dynamic>{
      if (id.isNotEmpty) 'id': id,
      'variant_label': label.text.trim(),
      'supplier_sku': sku.text.trim(),
      'supplier_rate': double.parse(rate.text.trim()).toStringAsFixed(2),
      'currency_code': _supplierCurrencyCode,
      'supply_mode': supplyMode,
      'available_quantity': int.parse(available.text.trim()),
      'minimum_supply_quantity': int.parse(minimum.text.trim()),
      'lead_time_days': int.parse(leadTime.text.trim()),
      'expected_availability_at': availability.isEmpty
          ? null
          : DateTime.parse(availability).toUtc().toIso8601String(),
      'fulfilment_capacity': int.parse(capacity.text.trim()),
      'warranty': warranty.text.trim(),
      'return_conditions': returns.text.trim(),
      'attribute_value_ids': const <String>[],
      'proposed_net_weight_grams': int.parse(netWeight.text.trim()),
      'proposed_shipping_weight_grams': int.parse(shippingWeight.text.trim()),
      'proposed_length_cm': double.parse(length.text.trim()),
      'proposed_width_cm': double.parse(width.text.trim()),
      'proposed_height_cm': double.parse(height.text.trim()),
      'proposed_ships_by_box': shipsByBox,
      'proposed_pieces_per_box': int.parse(piecesPerBox.text.trim()),
      'proposed_box_weight_grams': int.parse(boxWeight.text.trim()),
      'proposed_box_length_cm': double.parse(boxLength.text.trim()),
      'proposed_box_width_cm': double.parse(boxWidth.text.trim()),
      'proposed_box_height_cm': double.parse(boxHeight.text.trim()),
      'proposed_is_fragile': isFragile,
    };
    return payload;
  }

  void dispose() {
    for (final controller in [
      label,
      sku,
      rate,
      available,
      minimum,
      leadTime,
      expectedAvailabilityAt,
      capacity,
      warranty,
      returns,
      netWeight,
      shippingWeight,
      length,
      width,
      height,
      piecesPerBox,
      boxWeight,
      boxLength,
      boxWidth,
      boxHeight,
    ]) {
      controller.dispose();
    }
  }
}

class _BatchVariantSection extends StatelessWidget {
  final int index;
  final _BatchItemVariantDraft variant;
  final bool canRemove;
  final VoidCallback onRemove;
  final ValueChanged<String> onSupplyModeChanged;
  final VoidCallback onPickExpectedAvailability;
  final ValueChanged<bool> onShipsByBoxChanged;
  final ValueChanged<bool> onFragileChanged;

  const _BatchVariantSection({
    required this.index,
    required this.variant,
    required this.canRemove,
    required this.onRemove,
    required this.onSupplyModeChanged,
    required this.onPickExpectedAvailability,
    required this.onShipsByBoxChanged,
    required this.onFragileChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _BatchFormSection(
      title: '${'supplier_listing_variations'.tr} ${index + 1}',
      icon: Icons.tune_rounded,
      trailing: canRemove
          ? IconButton(
              onPressed: onRemove,
              tooltip: 'supplier_batch_item_remove_variant'.tr,
              icon: const Icon(Icons.delete_outline_rounded, color: errorRed),
            )
          : null,
      children: [
        _BatchFormField(
          label: 'supplier_listing_variation_label'.tr,
          controller: variant.label,
          requiredField: true,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_reference'.tr,
                controller: variant.sku,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_rate'.tr,
                controller: variant.rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                requiredField: true,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormValue(
                label: 'supplier_batch_currency'.tr,
                value: _supplierCurrencyCode,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _BatchFormDropdown(
                label: 'supplier_batch_supply_mode'.tr,
                value: variant.supplyMode,
                options: [
                  ('ready_stock', 'supplier_batch_ready_stock'.tr),
                  ('on_demand', 'supplier_batch_on_demand'.tr),
                ],
                onChanged: (value) {
                  if (value != null) onSupplyModeChanged(value);
                },
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_quantity'.tr,
                controller: variant.available,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_minimum'.tr,
                controller: variant.minimum,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_lead_time'.tr,
                controller: variant.leadTime,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_batch_fulfilment_capacity'.tr,
                controller: variant.capacity,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        _BatchFormField(
          label: 'supplier_batch_expected_availability'.tr,
          controller: variant.expectedAvailabilityAt,
          hint: '2026-12-03T08:43:10Z',
          readOnly: true,
          onTap: onPickExpectedAvailability,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_warranty'.tr,
                controller: variant.warranty,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_listing_returns'.tr,
                controller: variant.returns,
              ),
            ),
          ],
        ),
        Divider(height: 1.h, color: AppColorsTheme.borderColor(context)),
        UIHelper.verticalSpace(10.h),
        _BatchFormSectionLabel(label: 'supplier_batch_shipping_details'.tr),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormField(
                label: 'supplier_batch_net_weight'.tr,
                controller: variant.netWeight,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_batch_shipping_weight'.tr,
                controller: variant.shippingWeight,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormField(
                label: 'supplier_batch_length'.tr,
                controller: variant.length,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_batch_width'.tr,
                controller: variant.width,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            Expanded(
              child: _BatchFormField(
                label: 'supplier_batch_height'.tr,
                controller: variant.height,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
          ],
        ),
        _BatchToggle(
          title: 'supplier_batch_ships_by_box'.tr,
          value: variant.shipsByBox,
          onChanged: onShipsByBoxChanged,
        ),
        if (variant.shipsByBox) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _BatchFormField(
                  label: 'supplier_batch_pieces_per_box'.tr,
                  controller: variant.piecesPerBox,
                  keyboardType: TextInputType.number,
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: _BatchFormField(
                  label: 'supplier_batch_box_weight'.tr,
                  controller: variant.boxWeight,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _BatchFormField(
                  label: 'supplier_batch_box_length'.tr,
                  controller: variant.boxLength,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: _BatchFormField(
                  label: 'supplier_batch_box_width'.tr,
                  controller: variant.boxWidth,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: _BatchFormField(
                  label: 'supplier_batch_box_height'.tr,
                  controller: variant.boxHeight,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
        ],
        _BatchToggle(
          title: 'supplier_batch_fragile'.tr,
          value: variant.isFragile,
          onChanged: onFragileChanged,
        ),
      ],
    );
  }
}

class _BatchFormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? trailing;

  const _BatchFormSection({
    required this.title,
    required this.icon,
    required this.children,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.035),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          UIHelper.verticalSpace(13.h),
          ...children,
        ],
      ),
    );
  }
}

class _BatchFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool requiredField;
  final bool readOnly;
  final VoidCallback? onTap;

  const _BatchFormField({
    required this.label,
    required this.controller,
    this.hint = '',
    this.maxLines = 1,
    this.keyboardType,
    this.requiredField = false,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            requiredField ? '$label *' : label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(5.h),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColorsTheme.textMainColor(context),
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 11.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
              suffixIcon: readOnly
                  ? Icon(
                      Icons.calendar_month_outlined,
                      size: 18.sp,
                      color: primaryOrange,
                    )
                  : null,
              filled: true,
              fillColor: AppColorsTheme.background(context),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 11.w,
                vertical: 12.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11.r),
                borderSide: BorderSide(
                  color: AppColorsTheme.borderColor(context),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11.r),
                borderSide: const BorderSide(color: primaryOrange, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchFormValue extends StatelessWidget {
  final String label;
  final String value;

  const _BatchFormValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(5.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColorsTheme.background(context),
              borderRadius: BorderRadius.circular(11.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchFormDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<(String, String)> options;
  final ValueChanged<String?> onChanged;

  const _BatchFormDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final knownValues = options.map((option) => option.$1).toSet();
    final currentValue = value;
    final safeValue = knownValues.contains(currentValue)
        ? currentValue
        : currentValue != null && currentValue.isNotEmpty
        ? currentValue
        : '';
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(5.h),
          DropdownButtonFormField<String>(
            initialValue: safeValue,
            items: [
              DropdownMenuItem(value: '', child: Text('None'.tr)),
              if (currentValue != null &&
                  currentValue.isNotEmpty &&
                  !knownValues.contains(currentValue))
                DropdownMenuItem(
                  value: currentValue,
                  child: Text(currentValue),
                ),
              for (final option in options)
                DropdownMenuItem(
                  value: option.$1,
                  child: Text(
                    option.$2.isEmpty ? option.$1 : option.$2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColorsTheme.background(context),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 12.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11.r),
                borderSide: BorderSide(
                  color: AppColorsTheme.borderColor(context),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11.r),
                borderSide: const BorderSide(color: primaryOrange, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchFormSectionLabel extends StatelessWidget {
  final String label;

  const _BatchFormSectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w900,
          color: AppColorsTheme.textMainColor(context),
        ),
      ),
    );
  }
}

class _BatchToggle extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _BatchToggle({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: primaryOrange,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
