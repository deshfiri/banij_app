import 'dart:collection';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_listing_model.dart';

/// One variation row of the new listing form, each field as typed. A new
/// row starts with quantity 0 and minimum 1.
class NewSupplierListingVariation {
  final TextEditingController label;
  final TextEditingController reference;
  final TextEditingController rate;
  final TextEditingController quantity;
  final TextEditingController minimum;
  final TextEditingController leadTime;
  final TextEditingController warranty;
  final TextEditingController returnConditions;

  NewSupplierListingVariation()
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

  /// The row as an `items` entry of the create request (and a `variations`
  /// entry of the saved draft), with the fixed supply mode and placeholder
  /// shipping sizes.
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

/// State of the new listing request form: its text fields, the category
/// and brand picked, the variation rows and whether it is saving. After a
/// create the form is kept on the device as a draft, which fills the form
/// the next time it opens (see [restoreDraft]).
class NewSupplierListingController extends ChangeNotifier {
  /// Where the draft is kept on the device.
  static const draftKey = 'supplier_listing_draft';

  final productName = TextEditingController();
  final description = TextEditingController();
  final categorySuggestion = TextEditingController();
  final brandSuggestion = TextEditingController();
  final reviewNote = TextEditingController();

  /// The picked category option: its id, '' for None, null when none was
  /// picked or restored.
  String? category;

  /// The picked brand option, like [category].
  String? brand;

  /// True from the create request until the screen closes; back to false
  /// when the request fails.
  bool isSaving = false;

  final _variations = [NewSupplierListingVariation()];
  bool _disposed = false;

  /// The variation rows in order; there is always at least one.
  List<NewSupplierListingVariation> get variations =>
      UnmodifiableListView(_variations);

  /// Fills the product fields, category and brand from the saved draft (the
  /// variations are not restored). Nothing happens when there is no draft
  /// or it is malformed. Call it before the form is shown.
  void restoreDraft() {
    final raw = readDraft();
    if (raw is! String) return;
    try {
      final draft = jsonDecode(raw);
      if (draft is! Map) return;
      productName.text = draft['product_name']?.toString() ?? '';
      description.text = draft['description']?.toString() ?? '';
      category = draft['category']?.toString();
      brand = draft['brand']?.toString();
      categorySuggestion.text = draft['category_suggestion']?.toString() ?? '';
      brandSuggestion.text = draft['brand_suggestion']?.toString() ?? '';
      reviewNote.text = draft['review_note']?.toString() ?? '';
    } catch (_) {}
  }

  void setCategory(String? value) {
    category = value;
    _notify();
  }

  void setBrand(String? value) {
    brand = value;
    _notify();
  }

  /// Adds an empty variation row under the others.
  void addVariation() {
    _variations.add(NewSupplierListingVariation());
    _notify();
  }

  /// Why the form can't be sent, as the toast says it; null when it can.
  /// The product name is checked first. Then, when any row is invalid
  /// (counting a blank quantity or minimum as 0), the first problem found
  /// row by row is returned, this time counting a blank quantity or
  /// minimum as -1, so that it reads as negative.
  String? validationError() {
    if (productName.text.trim().isEmpty) {
      return 'Enter a product name';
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
    if (!invalidVariation) return null;
    // A row invalid above is always caught below, so this returns a
    // message.
    for (final variation in _variations) {
      final rate = double.tryParse(variation.rate.text.trim()) ?? 0;
      final quantity = int.tryParse(variation.quantity.text.trim()) ?? -1;
      final minimum = int.tryParse(variation.minimum.text.trim()) ?? -1;
      final leadTime = int.tryParse(variation.leadTime.text.trim());
      if (rate <= 0) {
        return 'Enter a valid supplier rate';
      }
      if (quantity < 0) {
        return 'Available quantity cannot be negative';
      }
      if (minimum < 0) {
        return 'Minimum supply quantity cannot be negative';
      }
      if (minimum > quantity) {
        return 'Minimum supply quantity cannot exceed available quantity';
      }
      if (leadTime != null && leadTime < 0) {
        return 'Lead time cannot be negative';
      }
    }
    return null;
  }

  /// Creates the listing request from the form, then saves the form as the
  /// draft. Throws when either fails, with [isSaving] back to false; on
  /// success it stays true while the screen closes. Check
  /// [validationError] first.
  Future<void> submit() async {
    final payload = _payload();
    try {
      isSaving = true;
      _notify();
      await createListing(payload);
      await writeDraft(jsonEncode(_draftJson()));
    } catch (_) {
      isSaving = false;
      _notify();
      rethrow;
    }
  }

  /// The create request body. A category or brand of '' or 'None' is sent
  /// as null.
  Map<String, dynamic> _payload() => {
    'product_name': productName.text.trim(),
    'description': description.text.trim(),
    'category_id': category == null || category!.isEmpty || category == 'None'
        ? null
        : category,
    'category_suggestion': categorySuggestion.text.trim(),
    'brand_id': brand == null || brand!.isEmpty || brand == 'None'
        ? null
        : brand,
    'brand_suggestion': brandSuggestion.text.trim(),
    'supplier_note': reviewNote.text.trim(),
    'items': _variations.map((variation) => variation.toJson()).toList(),
  };

  /// The draft kept on the device.
  Map<String, dynamic> _draftJson() => {
    'product_name': productName.text.trim(),
    'description': description.text.trim(),
    'category': category,
    'brand': brand,
    'category_suggestion': categorySuggestion.text.trim(),
    'brand_suggestion': brandSuggestion.text.trim(),
    'review_note': reviewNote.text.trim(),
    'variations': _variations.map((item) => item.toJson()).toList(),
  };

  /// The saved draft (a JSON string) from the device storage.
  @protected
  Object? readDraft() => GetStorage().read(draftKey);

  /// Saves [draft] (a JSON string) to the device storage.
  @protected
  Future<void> writeDraft(String draft) => GetStorage().write(draftKey, draft);

  /// The create request through the Rx (`POST /supplier/listings`).
  @protected
  Future<SupplierListingModel> createListing(Map<String, dynamic> payload) =>
      supplierListingRxObj.createListing(payload);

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
    reviewNote.dispose();
    for (final variation in _variations) {
      variation.dispose();
    }
    super.dispose();
  }
}
