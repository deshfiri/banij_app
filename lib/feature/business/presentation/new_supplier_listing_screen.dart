import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_dashboard_api.dart';
import '../../../providers/dashboard_provider.dart';

class NewSupplierListingScreen extends StatefulWidget {
  const NewSupplierListingScreen({super.key});

  @override
  State<NewSupplierListingScreen> createState() =>
      _NewSupplierListingScreenState();
}

class _SupplierListingVariation {
  final TextEditingController label;
  final TextEditingController reference;
  final TextEditingController rate;
  final TextEditingController quantity;
  final TextEditingController minimum;
  final TextEditingController leadTime;
  final TextEditingController warranty;
  final TextEditingController returnConditions;

  _SupplierListingVariation()
    : label = TextEditingController(),
      reference = TextEditingController(),
      rate = TextEditingController(),
      quantity = TextEditingController(text: '0'),
      minimum = TextEditingController(text: '1'),
      leadTime = TextEditingController(),
      warranty = TextEditingController(),
      returnConditions = TextEditingController();

  void dispose() {
    label.dispose();
    reference.dispose();
    rate.dispose();
    quantity.dispose();
    minimum.dispose();
    leadTime.dispose();
    warranty.dispose();
    returnConditions.dispose();
  }

  Map<String, dynamic> toJson() => {
    'variant_label': label.text.trim(),
    'supplier_sku': reference.text.trim(),
    'supplier_rate': _decimal(rate.text),
    'available_quantity': _int(quantity.text),
    'minimum_supply_quantity': _int(minimum.text),
    'lead_time_days': _nullableInt(leadTime.text),
    'warranty': warranty.text.trim(),
    'return_conditions': returnConditions.text.trim(),
    'supply_mode': 'ready_stock',
    'proposed_shipping_weight_grams': 1,
    'proposed_length_cm': 0.01,
    'proposed_width_cm': 0.01,
    'proposed_height_cm': 0.01,
    'proposed_ships_by_box': true,
    'proposed_pieces_per_box': 1,
    'proposed_box_weight_grams': 1,
    'proposed_box_length_cm': 0.01,
    'proposed_box_width_cm': 0.01,
    'proposed_box_height_cm': 0.01,
    'proposed_is_fragile': true,
  };
}

String _decimal(String value) {
  final number = double.tryParse(value.trim()) ?? 0;
  return number.toStringAsFixed(2);
}

int _int(String value) => int.tryParse(value.trim()) ?? 0;

int? _nullableInt(String value) =>
    value.trim().isEmpty ? null : int.tryParse(value.trim());

class _NewSupplierListingScreenState extends State<NewSupplierListingScreen> {
  final _storage = GetStorage();
  bool _isSaving = false;
  final _productName = TextEditingController();
  final _description = TextEditingController();
  final _categorySuggestion = TextEditingController();
  final _brandSuggestion = TextEditingController();
  final _reviewNote = TextEditingController();

  String? _category;
  String? _brand;
  final _variations = <_SupplierListingVariation>[_SupplierListingVariation()];

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  void _restoreDraft() {
    final raw = _storage.read('supplier_listing_draft');
    if (raw is! String) return;
    try {
      final draft = jsonDecode(raw);
      if (draft is! Map) return;
      _productName.text = draft['product_name']?.toString() ?? '';
      _description.text = draft['description']?.toString() ?? '';
      _category = draft['category']?.toString();
      _brand = draft['brand']?.toString();
      _categorySuggestion.text = draft['category_suggestion']?.toString() ?? '';
      _brandSuggestion.text = draft['brand_suggestion']?.toString() ?? '';
      _reviewNote.text = draft['review_note']?.toString() ?? '';
    } catch (_) {}
  }

  @override
  void dispose() {
    _productName.dispose();
    _description.dispose();
    _categorySuggestion.dispose();
    _brandSuggestion.dispose();
    _reviewNote.dispose();
    for (final variation in _variations) {
      variation.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _draftJson() => {
    'product_name': _productName.text.trim(),
    'description': _description.text.trim(),
    'category': _category,
    'brand': _brand,
    'category_suggestion': _categorySuggestion.text.trim(),
    'brand_suggestion': _brandSuggestion.text.trim(),
    'review_note': _reviewNote.text.trim(),
    'variations': _variations.map((item) => item.toJson()).toList(),
  };

  Future<void> _saveDraft() async {
    if (_isSaving) return;
    if (_productName.text.trim().isEmpty) {
      ToastUtil.showErrorMessage('Enter a product name');
      return;
    }
    final invalidVariation = _variations.where((variation) {
      final rate = double.tryParse(variation.rate.text.trim()) ?? 0;
      final quantity = int.tryParse(variation.quantity.text.trim()) ?? 0;
      final minimum = int.tryParse(variation.minimum.text.trim()) ?? 0;
      final leadTime = int.tryParse(variation.leadTime.text.trim());
      return rate <= 0 ||
          quantity < 0 ||
          minimum < 0 ||
          minimum > quantity ||
          (leadTime != null && leadTime < 0);
    }).isNotEmpty;
    if (invalidVariation) {
      for (final variation in _variations) {
        final rate = double.tryParse(variation.rate.text.trim()) ?? 0;
        final quantity = int.tryParse(variation.quantity.text.trim()) ?? -1;
        final minimum = int.tryParse(variation.minimum.text.trim()) ?? -1;
        final leadTime = int.tryParse(variation.leadTime.text.trim());
        if (rate <= 0) {
          ToastUtil.showErrorMessage('Enter a valid supplier rate');
          return;
        }
        if (quantity < 0) {
          ToastUtil.showErrorMessage('Available quantity cannot be negative');
          return;
        }
        if (minimum < 0) {
          ToastUtil.showErrorMessage(
            'Minimum supply quantity cannot be negative',
          );
          return;
        }
        if (minimum > quantity) {
          ToastUtil.showErrorMessage(
            'Minimum supply quantity cannot exceed available quantity',
          );
          return;
        }
        if (leadTime != null && leadTime < 0) {
          ToastUtil.showErrorMessage('Lead time cannot be negative');
          return;
        }
      }
      return;
    }

    final payload = <String, dynamic>{
      'product_name': _productName.text.trim(),
      'description': _description.text.trim(),
      'category_id':
          _category == null || _category!.isEmpty || _category == 'None'
          ? null
          : _category,
      'category_suggestion': _categorySuggestion.text.trim(),
      'brand_id': _brand == null || _brand!.isEmpty || _brand == 'None'
          ? null
          : _brand,
      'brand_suggestion': _brandSuggestion.text.trim(),
      'supplier_note': _reviewNote.text.trim(),
      'items': _variations.map((variation) => variation.toJson()).toList(),
    };

    try {
      setState(() => _isSaving = true);
      await SupplierDashboardApi.instance.createListing(payload);
      await _storage.write('supplier_listing_draft', jsonEncode(_draftJson()));
      if (!mounted) return;
      ToastUtil.showSuccessMessage('Listing draft saved');
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ToastUtil.showErrorMessage(
        error.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void _addVariation() {
    setState(() => _variations.add(_SupplierListingVariation()));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final catalogOptions = provider.catalogResponseModel?.options;
    final productOptions = provider.myProductResponse?.options;
    final categories = <(String, String)>[
      for (final option in catalogOptions?.categories ?? const [])
        (option.value ?? '', option.label ?? ''),
      for (final option in productOptions?.categories ?? const [])
        (option.value ?? '', option.label ?? ''),
    ];
    final brands = <(String, String)>[
      for (final option in catalogOptions?.brands ?? const [])
        (option.value ?? '', option.label ?? ''),
      for (final option in productOptions?.brands ?? const [])
        (option.value ?? '', option.label ?? ''),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_listing_form_title'.tr,
              subtitle: 'supplier_listing_form_subtitle'.tr,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ListingFormCard(
                        title: 'supplier_listing_product'.tr,
                        children: [
                          _FormField(
                            label: '${'supplier_listing_product_name'.tr} *',
                            controller: _productName,
                            hint: 'e.g. Organic green tea',
                          ),
                          _FormField(
                            label: 'supplier_listing_description'.tr,
                            controller: _description,
                            hint: 'Describe the product',
                            maxLines: 4,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _DropdownField(
                                  label: 'supplier_listing_category'.tr,
                                  value: _category,
                                  items: const [],
                                  labels: const [],
                                  options: categories,
                                  onChanged: (value) =>
                                      setState(() => _category = value),
                                ),
                              ),
                              UIHelper.horizontalSpace(10.w),
                              Expanded(
                                child: _FormField(
                                  label:
                                      'supplier_listing_category_suggestion'.tr,
                                  controller: _categorySuggestion,
                                  hint: 'Optional',
                                ),
                              ),
                            ],
                          ),
                          UIHelper.verticalSpace(14.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _DropdownField(
                                  label: 'supplier_listing_brand'.tr,
                                  value: _brand,
                                  items: const [],
                                  labels: const [],
                                  options: brands,
                                  onChanged: (value) =>
                                      setState(() => _brand = value),
                                ),
                              ),
                              UIHelper.horizontalSpace(10.w),
                              Expanded(
                                child: _FormField(
                                  label: 'supplier_listing_brand_suggestion'.tr,
                                  controller: _brandSuggestion,
                                  hint: 'Optional',
                                ),
                              ),
                            ],
                          ),
                          _FormField(
                            label: 'supplier_listing_note'.tr,
                            controller: _reviewNote,
                            hint: 'Add a note for the reviewer',
                            maxLines: 3,
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(14.h),
                      for (
                        var index = 0;
                        index < _variations.length;
                        index++
                      ) ...[
                        _VariationCard(
                          number: index + 1,
                          variation: _variations[index],
                        ),
                        UIHelper.verticalSpace(14.h),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _addVariation,
                              icon: const Icon(Icons.add_rounded),
                              label: Text('supplier_listing_add_variation'.tr),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryOrange,
                                minimumSize: Size.fromHeight(48.h),
                                side: BorderSide(
                                  color: primaryOrange.withValues(alpha: 0.55),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                            ),
                          ),
                          UIHelper.horizontalSpace(10.w),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _saveDraft,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryOrange,
                                foregroundColor: Colors.white,
                                minimumSize: Size.fromHeight(48.h),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              child: _isSaving
                                  ? SizedBox(
                                      width: 18.w,
                                      height: 18.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'supplier_listing_save_draft'.tr,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingFormCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ListingFormCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? darkCardBorderColor
              : AppColorsTheme.borderColor(context),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.15)
                : primaryOrange.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(14.h),
          ...children,
        ],
      ),
    );
  }
}

class _VariationCard extends StatelessWidget {
  final int number;
  final _SupplierListingVariation variation;

  const _VariationCard({required this.number, required this.variation});

  @override
  Widget build(BuildContext context) {
    return _ListingFormCard(
      title: '${'supplier_listing_variations'.tr} $number',
      children: [
        Row(
          children: [
            Expanded(
              child: _FormField(
                label: 'supplier_listing_variation_label'.tr,
                controller: variation.label,
                hint: 'Variation label',
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _FormField(
                label: 'supplier_listing_reference'.tr,
                controller: variation.reference,
                hint: 'SKU / reference',
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _FormField(
                label: '${'supplier_listing_rate'.tr} *',
                controller: variation.rate,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _FormField(
                label: '${'supplier_listing_quantity'.tr} *',
                controller: variation.quantity,
                hint: '0',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _FormField(
                label: 'supplier_listing_minimum'.tr,
                controller: variation.minimum,
                hint: 'Minimum quantity',
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _FormField(
                label: 'supplier_listing_lead_time'.tr,
                controller: variation.leadTime,
                hint: 'Days',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _FormField(
                label: 'supplier_listing_warranty'.tr,
                controller: variation.warranty,
                hint: 'Warranty',
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _FormField(
                label: 'supplier_listing_returns'.tr,
                controller: variation.returnConditions,
                hint: 'Return conditions',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: 12.5.sp,
              color: AppColorsTheme.textMainColor(context),
            ),
            decoration: _decoration(context, hint),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(BuildContext context, String hint) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 12.sp,
        color: AppColorsTheme.textMutedColor(context),
      ),
      filled: true,
      fillColor: AppColorsTheme.background(context),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      enabledBorder: border(AppColorsTheme.borderColor(context)),
      focusedBorder: border(primaryOrange, 1.5),
      border: border(AppColorsTheme.borderColor(context)),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final List<String> labels;
  final List<(String, String)> options;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    this.labels = const [],
    this.options = const [],
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dropdownItems = <DropdownMenuItem<String>>[
      const DropdownMenuItem<String>(value: '', child: Text('None')),
      for (
        var index = 0;
        index < (options.isNotEmpty ? options.length : items.length);
        index++
      )
        DropdownMenuItem<String>(
          value: options.isNotEmpty ? options[index].$1 : items[index],
          child: Text(
            options.isNotEmpty
                ? (options[index].$2.isEmpty
                      ? options[index].$1
                      : options[index].$2)
                : (labels.isNotEmpty ? labels[index] : items[index]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
    final safeValue =
        dropdownItems
            .map((item) => item.value)
            .where((itemValue) => itemValue == (value ?? ''))
            .isNotEmpty
        ? (value ?? '')
        : '';

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          DropdownButtonFormField<String>(
            initialValue: safeValue,
            items: dropdownItems,
            onChanged: onChanged,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primaryOrange,
              size: 18.sp,
            ),
            style: TextStyle(
              fontSize: 12.5.sp,
              color: AppColorsTheme.textMainColor(context),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColorsTheme.background(context),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 13.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: AppColorsTheme.borderColor(context),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: primaryOrange, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
