import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/custom_dropdown_field.dart';
import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/data/website_rx.dart';
import '../../../data/partner_website_api.dart';
import '../../../model/website_coupon_model.dart';
import '../../controllers/new_coupon_controller.dart';
import 'new_coupon_text_field.dart';

/// Discount section: the code, fixed or percentage, how much, what it
/// applies to and a private note.
class NewCouponDiscountFields extends StatelessWidget {
  const NewCouponDiscountFields({super.key});

  static final _upperCase = TextInputFormatter.withFunction(
    (_, value) => value.copyWith(text: value.text.toUpperCase()),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.read<NewCouponController>();
    final (type, scope) =
        context.select<NewCouponController, (CouponDiscountType, CouponScope)>((ctrl) => (ctrl.discountType, ctrl.scope));
    final isPercentage = type == CouponDiscountType.percentage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NewCouponTextField(
          label: 'Coupon code',
          controller: c.code,
          hint: 'e.g. WELCOME20',
          isRequired: true,
          icon: Icons.confirmation_number_outlined,
          formatters: [FilteringTextInputFormatter.deny(RegExp(r'\s')), _upperCase],
          validator: NewCouponRules.code,
        ),
        UIHelper.verticalSpace(14.h),
        CustomFieldLabel(label: 'Discount type'.tr),
        Row(
          children: [
            Expanded(
              child: _TypeTile(
                symbol: '৳',
                label: CouponDiscountType.fixed.label.tr,
                selected: !isPercentage,
                onTap: () => c.setDiscountType(CouponDiscountType.fixed),
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _TypeTile(
                symbol: '%',
                label: CouponDiscountType.percentage.label.tr,
                selected: isPercentage,
                onTap: () => c.setDiscountType(CouponDiscountType.percentage),
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        NewCouponTextField(
          label: 'Amount off',
          controller: c.amount,
          hint: isPercentage ? 'e.g. 20' : 'e.g. 150',
          isRequired: true,
          symbol: isPercentage ? '%' : '৳',
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          formatters: NewCouponTextField.moneyFormatters,
          validator: (value) => NewCouponRules.amount(value, type),
        ),
        UIHelper.verticalSpace(14.h),
        CustomFieldLabel(label: 'Applies to'.tr),
        CustomDropdownField<CouponScope>(
          value: scope,
          items: CouponScope.values,
          itemLabelBuilder: (s) => s.label.tr,
          onChanged: (newScope) {
            if (newScope != null) c.setScope(newScope);
          },
        ),
        if (scope != CouponScope.entireCart) ...[
          UIHelper.verticalSpace(10.h),
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showDialog<({List<String> ids, List<String> names})>(
                context: context,
                builder: (_) => _ItemSelectionDialog(scope: scope, initialSelectedIds: c.selectedIds),
              );
              if (result != null) {
                c.setSelectedItems(result.ids, result.names);
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryOrange,
              side: BorderSide(color: primaryOrange.withValues(alpha: 0.5)),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            icon: Icon(Icons.checklist_rounded, size: 18.sp),
            label: Text(
              c.selectedIds.isEmpty
                  ? (scope == CouponScope.products ? 'Select Products' : (scope == CouponScope.categories ? 'Select Categories' : 'Select Brands')).tr
                  : c.selectedNames.isNotEmpty
                      ? c.selectedNames.join(', ')
                      : '@count items selected'.trParams({'count': '${c.selectedIds.length}'}),
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            ),
          ),
          if (c.selectedIds.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColorsTheme.cardBg(context),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorsTheme.borderColor(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < c.selectedIds.length; i++) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Row(
                        children: [
                          Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              color: primaryOrange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(Icons.check_circle_rounded, color: primaryOrange, size: 20.sp),
                          ),
                          UIHelper.horizontalSpace(10.w),
                          Expanded(
                            child: Text(
                              i < c.selectedNames.length ? c.selectedNames[i] : 'ID: ${c.selectedIds[i]}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close_rounded, size: 18.sp, color: AppColorsTheme.textMutedColor(context)),
                            onPressed: () {
                              final updatedIds = List<String>.from(c.selectedIds)..removeAt(i);
                              final updatedNames = List<String>.from(c.selectedNames);
                              if (i < updatedNames.length) updatedNames.removeAt(i);
                              c.setSelectedItems(updatedIds, updatedNames);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
        UIHelper.verticalSpace(14.h),
        NewCouponTextField(
          label: 'Note for yourself',
          controller: c.note,
          hint: 'Optional',
          icon: Icons.sticky_note_2_outlined,
        ),
      ],
    );
  }
}

/// Selection dialog for products, categories, or brands with thumbnails.
class _ItemSelectionDialog extends StatefulWidget {
  final CouponScope scope;
  final List<String> initialSelectedIds;

  const _ItemSelectionDialog({required this.scope, required this.initialSelectedIds});

  @override
  State<_ItemSelectionDialog> createState() => _ItemSelectionDialogState();
}

class _ItemSelectionDialogState extends State<_ItemSelectionDialog> {
  bool _isLoading = true;
  List<({String id, String name, String? imageUrl})> _items = [];
  late final Set<String> _selected = Set.from(widget.initialSelectedIds);

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final websiteId = WebsiteRx.savedWebsiteId;
      if (widget.scope == CouponScope.products) {
        final page = await PartnerWebsiteApi.instance.products(websiteId);
        _items = page.products.map((p) => (id: p.id, name: p.name, imageUrl: p.imageUrl)).toList();
      } else if (widget.scope == CouponScope.categories) {
        final cats = await PartnerWebsiteApi.instance.categories(websiteId);
        _items = cats.map((cat) => (id: cat.id, name: cat.name, imageUrl: null)).toList();
      } else {
        _items = [
          (id: 'brand_1', name: 'V&G Professional', imageUrl: null),
          (id: 'brand_2', name: 'Double Spring', imageUrl: null),
          (id: 'brand_3', name: 'L-S60 Tactical', imageUrl: null),
          (id: 'brand_4', name: 'Smart Bluetooth', imageUrl: null),
        ];
      }
    } catch (_) {
      _items = [];
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.scope == CouponScope.products
        ? 'Select Products'
        : (widget.scope == CouponScope.categories ? 'Select Categories' : 'Select Brands');

    return Dialog(
      backgroundColor: AppColorsTheme.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Container(
        width: 340.w,
        height: 440.h,
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title.tr,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
            ),
            UIHelper.verticalSpace(12.h),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: primaryOrange))
                  : _items.isEmpty
                      ? Center(child: Text('No items found'.tr, style: TextStyle(color: AppColorsTheme.textMutedColor(context))))
                      : ListView.builder(
                          itemCount: _items.length,
                          itemBuilder: (_, index) {
                            final item = _items[index];
                            final isSelected = _selected.contains(item.id);
                            return CheckboxListTile(
                              value: isSelected,
                              activeColor: primaryOrange,
                              secondary: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: Image.network(item.imageUrl!, width: 36.w, height: 36.w, fit: BoxFit.cover),
                                    )
                                  : Container(
                                      width: 36.w,
                                      height: 36.w,
                                      decoration: BoxDecoration(
                                        color: primaryOrange.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Icon(Icons.image_outlined, color: primaryOrange, size: 18.sp),
                                    ),
                              title: Text(item.name, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context))),
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selected.add(item.id);
                                  } else {
                                    _selected.remove(item.id);
                                  }
                                });
                              },
                            );
                          },
                        ),
            ),
            UIHelper.verticalSpace(16.h),
            ElevatedButton(
              onPressed: () {
                final selectedItems = _items.where((i) => _selected.contains(i.id)).toList();
                Navigator.pop(
                  context,
                  (
                    ids: selectedItems.map((i) => i.id).toList(),
                    names: selectedItems.map((i) => i.name).toList(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text('Done'.tr, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

/// One discount type: its symbol and name, tinted and outlined in orange
/// when [selected].
class _TypeTile extends StatelessWidget {
  final String symbol;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeTile({required this.symbol, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.r);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? primaryOrange.withValues(alpha: 0.07) : AppColorsTheme.innerCardBg(context),
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? primaryOrange : AppColorsTheme.borderColor(context),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 28.w,
                  height: 28.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? primaryOrange : AppColorsTheme.borderColor(context),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    symbol,
                    style: TextStyle(
                      fontSize: 14.sp,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      color: selected ? Colors.white : AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: selected ? primaryOrange : AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
