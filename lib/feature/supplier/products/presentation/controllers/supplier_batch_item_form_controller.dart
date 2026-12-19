import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_listing_batch_model.dart';

/// The currency every batch variant rate is sent in.
const supplierBatchCurrencyCode = 'BDT';

/// State of the batch product form: the product fields, its variants and
/// the save that adds a product to batch [lotId], or edits [item] in it.
/// Owns every text field's controller and disposes them.
class SupplierBatchItemFormController extends ChangeNotifier {
  final String lotId;

  /// The product being edited; null when adding one.
  final SupplierListingBatchItem? item;

  final productName = TextEditingController();
  final description = TextEditingController();
  final categorySuggestion = TextEditingController();
  final brandSuggestion = TextEditingController();
  final supplierNote = TextEditingController();

  /// The product's variants; never fewer than one.
  final variants = <SupplierBatchVariantDraft>[];
  String? categoryId;
  String? brandId;
  bool isSaving = false;

  bool _disposed = false;

  /// Starts with one empty variant, or with [item]'s fields and variants
  /// when editing.
  SupplierBatchItemFormController({required this.lotId, this.item}) {
    final item = this.item;
    if (item == null) {
      variants.add(SupplierBatchVariantDraft());
      return;
    }
    productName.text = item.name;
    description.text = item.description;
    categoryId = item.categoryId.isEmpty ? null : item.categoryId;
    categorySuggestion.text = item.categorySuggestion;
    brandId = item.brandId.isEmpty ? null : item.brandId;
    brandSuggestion.text = item.brandSuggestion;
    supplierNote.text = item.supplierNote;
    variants.addAll(item.variants.map(SupplierBatchVariantDraft.fromModel));
    if (variants.isEmpty) variants.add(SupplierBatchVariantDraft());
  }

  bool get isEditing => item != null;

  void setCategory(String? value) {
    categoryId = value;
    _notify();
  }

  void setBrand(String? value) {
    brandId = value;
    _notify();
  }

  void addVariant() {
    variants.add(SupplierBatchVariantDraft());
    _notify();
  }

  /// Removes variant [index]; the last one stays.
  void removeVariant(int index) {
    if (variants.length == 1) return;
    variants.removeAt(index).dispose();
    _notify();
  }

  void setSupplyMode(int index, String value) {
    variants[index].supplyMode = value;
    _notify();
  }

  void setShipsByBox(int index, bool value) {
    variants[index].shipsByBox = value;
    _notify();
  }

  void setFragile(int index, bool value) {
    variants[index].isFragile = value;
    _notify();
  }

  /// The first problem with the form, to show the supplier; null when it
  /// can be sent.
  String? validate() {
    if (lotId.isEmpty) return 'supplier_batch_missing_id'.tr;
    if (productName.text.trim().isEmpty) {
      return 'supplier_batch_item_name_required'.tr;
    }
    if (variants.isEmpty) return 'supplier_batch_item_variant_required'.tr;

    for (var index = 0; index < variants.length; index++) {
      final variant = variants[index];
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
    if (isEditing && item!.id.isEmpty) {
      return 'supplier_batch_item_id_missing'.tr;
    }
    return null;
  }

  /// Sends the product: an update of [item] when editing, otherwise a new
  /// product in the batch. Call only once [validate] passes. [isSaving] is
  /// true meanwhile. Throws when it is refused.
  Future<void> submit() async {
    isSaving = true;
    _notify();
    try {
      final payload = _payload();
      if (isEditing) {
        await sendUpdateItem(lotId, item!.id, payload);
      } else {
        await sendAddItem(lotId, payload);
      }
    } finally {
      isSaving = false;
      _notify();
    }
  }

  Map<String, dynamic> _payload() => {
    'product_name': productName.text.trim(),
    'description': description.text.trim(),
    'category_id': _emptyToNull(categoryId),
    'category_suggestion': categorySuggestion.text.trim(),
    'brand_id': _emptyToNull(brandId),
    'brand_suggestion': brandSuggestion.text.trim(),
    'supplier_note': supplierNote.text.trim(),
    'items': variants.map((variant) => variant.toJson()).toList(),
  };

  String? _emptyToNull(String? value) =>
      value == null || value.isEmpty ? null : value;

  /// `POST /supplier/listing-lots/{lot}/items` through the Rx.
  @protected
  Future<void> sendAddItem(String lot, Map<String, dynamic> payload) =>
      supplierListingBatchRxObj.addBatchItem(lot, payload);

  /// `PATCH /supplier/listing-lots/{lot}/items/{item}` through the Rx.
  @protected
  Future<void> sendUpdateItem(
    String lot,
    String item,
    Map<String, dynamic> payload,
  ) => supplierListingBatchRxObj.updateBatchItem(lot, item, payload);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    productName.dispose();
    description.dispose();
    categorySuggestion.dispose();
    brandSuggestion.dispose();
    supplierNote.dispose();
    for (final variant in variants) {
      variant.dispose();
    }
    super.dispose();
  }
}

/// One variant row of the form: its text fields, supply mode and shipping
/// switches. New rows start with the API's defaults.
class SupplierBatchVariantDraft {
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

  SupplierBatchVariantDraft()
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

  SupplierBatchVariantDraft.fromModel(SupplierListingBatchVariant value)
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

  /// The whole-number fields by their label key, in validation order.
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

  /// The decimal fields by their label key, in validation order.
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
      'currency_code': supplierBatchCurrencyCode,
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
