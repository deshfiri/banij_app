import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../common_widget/gradient_button.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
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

/// Bottom sheet to price, promote, describe and place a selection.
/// [onSave] gets only the changed keys and returns null or an error to show.
class EditWebsiteProductSheet extends StatefulWidget {
  final WebsiteProduct product;
  final List<WebsiteCategory> categories;
  final Future<String?> Function(Map<String, dynamic> changes) onSave;

  const EditWebsiteProductSheet({super.key, required this.product, required this.categories, required this.onSave});

  /// True when saved.
  static Future<bool> show(
    BuildContext context, {
    required WebsiteProduct product,
    required List<WebsiteCategory> categories,
    required Future<String?> Function(Map<String, dynamic> changes) onSave,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColorsTheme.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (_) => EditWebsiteProductSheet(product: product, categories: categories, onSave: onSave),
    );
    return saved == true;
  }

  @override
  State<EditWebsiteProductSheet> createState() => _EditWebsiteProductSheetState();
}

class _EditWebsiteProductSheetState extends State<EditWebsiteProductSheet> {
  late final WebsiteProductEdits _initial = WebsiteProductEdits.of(widget.product);
  late final _price = TextEditingController(text: _initial.price);
  late final _promoPrice = TextEditingController(text: _initial.promotionalPrice);
  late final _promoTitle = TextEditingController(text: _initial.promoTitle);
  late final _description = TextEditingController(text: _initial.marketingDescription);
  late final _order = TextEditingController(text: _initial.displayOrder);
  late DateTime? _start = _initial.promotionStartsAt;
  late DateTime? _end = _initial.promotionEndsAt;
  late String? _categoryId = _initial.categoryId;
  late bool _featured = _initial.isFeatured;
  bool _saving = false;
  String? _error;

  PricingTerms get _terms => widget.product.terms;

  @override
  void dispose() {
    for (final c in [_price, _promoPrice, _promoTitle, _description, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  WebsiteProductEdits get _edits => WebsiteProductEdits(
        price: _price.text,
        promotionalPrice: _promoPrice.text,
        promotionStartsAt: _start,
        promotionEndsAt: _end,
        promoTitle: _promoTitle.text,
        marketingDescription: _description.text,
        categoryId: _categoryId,
        displayOrder: _order.text,
        isFeatured: _featured,
      );

  Future<void> _save() async {
    final edits = _edits;
    final problem = edits.validate(_terms);
    if (problem != null) {
      setState(() => _error = problem.tr);
      return;
    }
    final changes = edits.changesFrom(widget.product);
    if (changes.isEmpty) {
      Navigator.pop(context, false);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(changes);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final current = start ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) setState(() => start ? _start = picked : _end = picked);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final range = _terms.rangeText;
    final suggested = _terms.suggested;
    final validCategory = widget.categories.any((c) => c.id == _categoryId) ? _categoryId : null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(color: AppColorsTheme.borderColor(context), borderRadius: BorderRadius.circular(2.r)),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Text('Edit product'.tr, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context))),
            UIHelper.verticalSpace(2.h),
            Text(widget.product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5.sp, color: muted)),
            UIHelper.verticalSpace(18.h),

            _SectionLabel('Price'.tr),
            _MoneyField(controller: _price, hint: 'Selling price'.tr, locked: _terms.isLocked('price')),
            if (range != null || suggested != null) ...[
              UIHelper.verticalSpace(6.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (range != null) Text('${'Allowed'.tr}: $range', style: TextStyle(fontSize: 11.5.sp, color: muted)),
                  if (suggested != null && !_terms.isLocked('price'))
                    ActionChip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${'Suggested'.tr} ${suggested.display}'),
                      labelStyle: TextStyle(fontSize: 11.sp, color: primaryOrange, fontWeight: FontWeight.w700),
                      backgroundColor: primaryOrange.withValues(alpha: 0.1),
                      side: BorderSide(color: primaryOrange.withValues(alpha: 0.3)),
                      onPressed: () => setState(() => _price.text = suggested.amount),
                    ),
                ],
              ),
            ],
            UIHelper.verticalSpace(16.h),

            _SectionLabel('Promotion'.tr),
            _MoneyField(controller: _promoPrice, hint: 'Promotional price (optional)'.tr, locked: _terms.isLocked('promotional_price')),
            UIHelper.verticalSpace(8.h),
            Row(
              children: [
                Expanded(
                  child: _DateButton(
                    label: 'Starts'.tr,
                    value: _start,
                    locked: _terms.isLocked('promotion_starts_at'),
                    onTap: () => _pickDate(start: true),
                    onClear: () => setState(() => _start = null),
                  ),
                ),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: _DateButton(
                    label: 'Ends'.tr,
                    value: _end,
                    locked: _terms.isLocked('promotion_ends_at'),
                    onTap: () => _pickDate(start: false),
                    onClear: () => setState(() => _end = null),
                  ),
                ),
              ],
            ),
            UIHelper.verticalSpace(8.h),
            _TextField(controller: _promoTitle, hint: 'Promotion title (optional)'.tr, maxLength: 120, locked: _terms.isLocked('promo_title')),
            UIHelper.verticalSpace(8.h),

            _SectionLabel('Description'.tr),
            _TextField(
              controller: _description,
              hint: 'Marketing description (optional)'.tr,
              maxLength: 1000,
              maxLines: 4,
              locked: _terms.isLocked('marketing_description'),
            ),
            UIHelper.verticalSpace(8.h),

            _SectionLabel('Placement'.tr),
            DropdownButtonFormField<String?>(
              initialValue: validCategory,
              isExpanded: true,
              decoration: _decoration(context, 'Category'.tr),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text('No category'.tr)),
                for (final c in widget.categories) DropdownMenuItem<String?>(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: _terms.isLocked('website_category_id') ? null : (value) => setState(() => _categoryId = value),
            ),
            UIHelper.verticalSpace(10.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _order,
                    enabled: !_terms.isLocked('display_order'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _decoration(context, 'Display order'.tr),
                  ),
                ),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text('Featured'.tr, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                    value: _featured,
                    activeTrackColor: primaryOrange,
                    onChanged: _terms.isLocked('is_featured') ? null : (v) => setState(() => _featured = v),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              UIHelper.verticalSpace(12.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(color: errorRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: errorRed, size: 18.sp),
                    UIHelper.horizontalSpace(8.w),
                    Expanded(child: Text(_error!, style: TextStyle(fontSize: 12.5.sp, color: errorRed))),
                  ],
                ),
              ),
            ],
            UIHelper.verticalSpace(18.h),
            GradientButton(label: 'Save changes'.tr, height: 50, isLoading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

InputDecoration _decoration(BuildContext context, String label, {bool locked = false}) => InputDecoration(
      labelText: label,
      suffixIcon: locked ? Icon(Icons.lock_outline_rounded, size: 18.sp) : null,
      filled: true,
      fillColor: AppColorsTheme.inputFill(context),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: AppColorsTheme.borderColor(context))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: AppColorsTheme.borderColor(context))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: primaryOrange, width: 1.4)),
      isDense: true,
    );

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Text(text, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context))),
      );
}

class _MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool locked;

  const _MoneyField({required this.controller, required this.hint, required this.locked});

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        enabled: !locked,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        decoration: _decoration(context, hint, locked: locked).copyWith(prefixText: '৳ '),
      );
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final int maxLines;
  final bool locked;

  const _TextField({required this.controller, required this.hint, required this.maxLength, this.maxLines = 1, required this.locked});

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        enabled: !locked,
        maxLength: maxLength,
        maxLines: maxLines,
        decoration: _decoration(context, hint, locked: locked),
      );
}

class _DateButton extends StatelessWidget {
  final String label;
  final DateTime? value;
  final bool locked;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _DateButton({required this.label, required this.value, required this.locked, required this.onTap, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: locked ? null : onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: InputDecorator(
        decoration: _decoration(context, label, locked: locked).copyWith(
          suffixIcon: value != null && !locked
              ? IconButton(icon: Icon(Icons.close_rounded, size: 16.sp), onPressed: onClear)
              : Icon(locked ? Icons.lock_outline_rounded : Icons.calendar_today_rounded, size: 16.sp),
        ),
        child: Text(
          value == null ? '—' : DateFormat('dd MMM yyyy').format(value!),
          style: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMainColor(context)),
        ),
      ),
    );
  }
}
