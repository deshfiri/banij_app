import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../model/partner_website_models.dart';

/// The values in the edit form, and what changed against the selection.
/// Only edited keys are sent (`PATCH` changes only the keys sent).
class WebsiteProductEdits {
  final String price;
  final String promotionalPrice;
  final DateTime? promotionStartsAt;
  final DateTime? promotionEndsAt;
  final String promoTitle;
  final String marketingDescription;
  final String? categoryId;
  final String displayOrder;
  final bool isFeatured;

  const WebsiteProductEdits({
    required this.price,
    required this.promotionalPrice,
    required this.promotionStartsAt,
    required this.promotionEndsAt,
    required this.promoTitle,
    required this.marketingDescription,
    required this.categoryId,
    required this.displayOrder,
    required this.isFeatured,
  });

  factory WebsiteProductEdits.of(WebsiteProduct p) => WebsiteProductEdits(
    price: p.price?.amount ?? '',
    promotionalPrice: p.promotionalPrice?.amount ?? '',
    promotionStartsAt: p.promotionStartsAt?.toLocal(),
    promotionEndsAt: p.promotionEndsAt?.toLocal(),
    promoTitle: p.promoTitle ?? '',
    marketingDescription: p.marketingDescription ?? '',
    categoryId: p.category?.id,
    displayOrder: '${p.displayOrder}',
    isFeatured: p.isFeatured,
  );

  static final _money = RegExp(r'^\d+(\.\d{1,2})?$');

  /// The first problem with the input, or null.
  String? validate(PricingTerms terms) {
    if (!terms.isLocked('price') && price.trim().isNotEmpty && !_money.hasMatch(price.trim())) {
      return 'Enter the price like 1250 or 1250.50';
    }
    if (promotionalPrice.trim().isNotEmpty && !_money.hasMatch(promotionalPrice.trim())) {
      return 'Enter the promotional price like 1100 or 1100.50';
    }
    final start = promotionStartsAt, end = promotionEndsAt;
    if (start != null && end != null && !end.isAfter(start)) return 'The promotion must end after it starts';
    final order = int.tryParse(displayOrder.trim());
    if (displayOrder.trim().isNotEmpty && (order == null || order < 0 || order > 100000)) {
      return 'Display order must be a number from 0 to 100000';
    }
    return null;
  }

  /// The PATCH body: only what differs from [original], skipping locked
  /// fields. Money as two-decimal Taka strings; dates as ISO 8601 with offset.
  Map<String, dynamic> changesFrom(WebsiteProduct original) {
    final before = WebsiteProductEdits.of(original);
    final terms = original.terms;
    final changes = <String, dynamic>{};
    void put(String key, Object? value) {
      if (!terms.isLocked(key)) changes[key] = value;
    }

    final newPrice = _decimal(price);
    if (newPrice != null && newPrice != _decimal(before.price)) put('price', newPrice);
    final newPromo = _decimal(promotionalPrice);
    if (newPromo != _decimal(before.promotionalPrice)) put('promotional_price', newPromo);
    if (!_sameDay(promotionStartsAt, before.promotionStartsAt)) {
      put('promotion_starts_at', promotionStartsAt == null ? null : iso(_startOfDay(promotionStartsAt!)));
    }
    if (!_sameDay(promotionEndsAt, before.promotionEndsAt)) {
      put('promotion_ends_at', promotionEndsAt == null ? null : iso(_endOfDay(promotionEndsAt!)));
    }
    if (promoTitle.trim() != before.promoTitle.trim()) put('promo_title', _orNull(promoTitle));
    if (marketingDescription.trim() != before.marketingDescription.trim()) {
      put('marketing_description', _orNull(marketingDescription));
    }
    if (categoryId != before.categoryId) put('website_category_id', categoryId);
    final order = int.tryParse(displayOrder.trim());
    if (order != null && order != int.tryParse(before.displayOrder)) put('display_order', order);
    if (isFeatured != before.isFeatured) put('is_featured', isFeatured);
    return changes;
  }

  /// "1250" → "1250.00"; blank → null. (Formats the person's input; no
  /// price is calculated.)
  static String? _decimal(String text) {
    final t = text.trim();
    if (t.isEmpty) return null;
    final value = double.tryParse(t);
    return value == null ? t : value.toStringAsFixed(2);
  }

  static String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();

  static bool _sameDay(DateTime? a, DateTime? b) =>
      a == null || b == null ? a == b : a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _endOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59);

  /// ISO 8601 with the local offset: "2026-12-01T00:00:00+06:00".
  static String iso(DateTime local) {
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return "${DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(local)}$sign$hours:$minutes";
  }
}

/// State of the edit product sheet: the form (filled from [product]),
/// whether it is saving and the error shown under it. [onSave] gets only
/// the changed keys and returns null or an error to show.
class EditWebsiteProductController extends ChangeNotifier {
  final WebsiteProduct product;
  final Future<String?> Function(Map<String, dynamic> changes) onSave;

  final TextEditingController price;
  final TextEditingController promotionalPrice;
  final TextEditingController promoTitle;
  final TextEditingController marketingDescription;
  final TextEditingController displayOrder;

  DateTime? promotionStartsAt;
  DateTime? promotionEndsAt;
  String? categoryId;
  bool isFeatured;
  bool isSaving = false;

  /// The first problem with the input, or the message [onSave] returned.
  String? error;

  bool _disposed = false;

  EditWebsiteProductController({
    required WebsiteProduct product,
    required Future<String?> Function(Map<String, dynamic> changes) onSave,
  }) : this._(product, onSave, WebsiteProductEdits.of(product));

  EditWebsiteProductController._(this.product, this.onSave, WebsiteProductEdits initial)
    : price = TextEditingController(text: initial.price),
      promotionalPrice = TextEditingController(text: initial.promotionalPrice),
      promoTitle = TextEditingController(text: initial.promoTitle),
      marketingDescription = TextEditingController(text: initial.marketingDescription),
      displayOrder = TextEditingController(text: initial.displayOrder),
      promotionStartsAt = initial.promotionStartsAt,
      promotionEndsAt = initial.promotionEndsAt,
      categoryId = initial.categoryId,
      isFeatured = initial.isFeatured;

  PricingTerms get terms => product.terms;

  /// What the form holds now.
  WebsiteProductEdits get edits => WebsiteProductEdits(
    price: price.text,
    promotionalPrice: promotionalPrice.text,
    promotionStartsAt: promotionStartsAt,
    promotionEndsAt: promotionEndsAt,
    promoTitle: promoTitle.text,
    marketingDescription: marketingDescription.text,
    categoryId: categoryId,
    displayOrder: displayOrder.text,
    isFeatured: isFeatured,
  );

  /// Puts the suggested [amount] in the price field.
  void useSuggestedPrice(String amount) {
    price.text = amount;
    _notify();
  }

  /// The promotion's first day; null clears it.
  void setPromotionStart(DateTime? value) {
    promotionStartsAt = value;
    _notify();
  }

  /// The promotion's last day; null clears it.
  void setPromotionEnd(DateTime? value) {
    promotionEndsAt = value;
    _notify();
  }

  void setCategory(String? id) {
    categoryId = id;
    _notify();
  }

  void setFeatured(bool value) {
    isFeatured = value;
    _notify();
  }

  /// Checks the form and sends only the changed keys through [onSave].
  /// Returns what the sheet closes with: true once saved, false when
  /// nothing changed (nothing is sent). Returns null when it stays open
  /// showing [error]: the first problem with the input (nothing is sent)
  /// or [onSave]'s message. [isSaving] stays true once saved.
  Future<bool?> save() async {
    final edits = this.edits;
    final problem = edits.validate(terms);
    if (problem != null) {
      error = problem.tr;
      _notify();
      return null;
    }
    final changes = edits.changesFrom(product);
    if (changes.isEmpty) return false;
    isSaving = true;
    error = null;
    _notify();
    final failure = await onSave(changes);
    if (failure == null) return true;
    isSaving = false;
    error = failure;
    _notify();
    return null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final c in [price, promotionalPrice, promoTitle, marketingDescription, displayOrder]) {
      c.dispose();
    }
    super.dispose();
  }
}
