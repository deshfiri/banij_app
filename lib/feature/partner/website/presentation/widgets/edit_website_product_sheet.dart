import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../model/partner_website_models.dart';
import '../controllers/edit_website_product_controller.dart';
import 'edit_website_product_fields.dart';

export '../controllers/edit_website_product_controller.dart' show WebsiteProductEdits;

/// Bottom sheet to price, promote, describe and place a selection.
/// [onSave] gets only the changed keys and returns null or an error to show.
/// Pass a [controller] to drive it from outside (tests); otherwise it
/// creates one for [product].
class EditWebsiteProductSheet extends StatelessWidget {
  final WebsiteProduct product;
  final List<WebsiteCategory> categories;
  final Future<String?> Function(Map<String, dynamic> changes) onSave;
  final EditWebsiteProductController? controller;

  const EditWebsiteProductSheet({
    super.key,
    required this.product,
    required this.categories,
    required this.onSave,
    this.controller,
  });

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
  Widget build(BuildContext context) {
    final view = _EditWebsiteProductView(categories: categories);
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: view);
    }
    return ChangeNotifierProvider(
      create: (_) => EditWebsiteProductController(product: product, onSave: onSave),
      child: view,
    );
  }
}

/// The sheet's form, rebuilt as the controller changes.
class _EditWebsiteProductView extends StatelessWidget {
  final List<WebsiteCategory> categories;

  const _EditWebsiteProductView({required this.categories});

  /// Saves through the controller and closes with its result; stays open
  /// when it shows an error.
  Future<void> _save(BuildContext context) async {
    final saved = await context.read<EditWebsiteProductController>().save();
    if (saved == null || !context.mounted) return;
    Navigator.pop(context, saved);
  }

  Future<void> _pickDate(BuildContext context, {required bool start}) async {
    final controller = context.read<EditWebsiteProductController>();
    final now = DateTime.now();
    final current = start ? controller.promotionStartsAt : controller.promotionEndsAt;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null) return;
    if (start) {
      controller.setPromotionStart(picked);
    } else {
      controller.setPromotionEnd(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EditWebsiteProductController>();
    final terms = controller.terms;
    final muted = AppColorsTheme.textMutedColor(context);
    final range = terms.rangeText;
    final suggested = terms.suggested;
    final categoryId = controller.categoryId;
    final validCategory = categories.any((c) => c.id == categoryId) ? categoryId : null;
    final error = controller.error;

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
                decoration: BoxDecoration(
                  color: AppColorsTheme.borderColor(context),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Text(
              'Edit product'.tr,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(2.h),
            Text(
              controller.product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5.sp, color: muted),
            ),
            UIHelper.verticalSpace(18.h),

            EditProductSectionLabel('Price'.tr),
            EditProductMoneyField(
              controller: controller.price,
              hint: 'Selling price'.tr,
              locked: terms.isLocked('price'),
            ),
            if (range != null || suggested != null) ...[
              UIHelper.verticalSpace(6.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (range != null)
                    Text(
                      '${'Allowed'.tr}: $range',
                      style: TextStyle(fontSize: 11.5.sp, color: muted),
                    ),
                  if (suggested != null && !terms.isLocked('price'))
                    ActionChip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${'Suggested'.tr} ${suggested.display}'),
                      labelStyle: TextStyle(fontSize: 11.sp, color: primaryOrange, fontWeight: FontWeight.w700),
                      backgroundColor: primaryOrange.withValues(alpha: 0.1),
                      side: BorderSide(color: primaryOrange.withValues(alpha: 0.3)),
                      onPressed: () => controller.useSuggestedPrice(suggested.amount),
                    ),
                ],
              ),
            ],
            UIHelper.verticalSpace(16.h),

            EditProductSectionLabel('Promotion'.tr),
            EditProductMoneyField(
              controller: controller.promotionalPrice,
              hint: 'Promotional price (optional)'.tr,
              locked: terms.isLocked('promotional_price'),
            ),
            UIHelper.verticalSpace(8.h),
            Row(
              children: [
                Expanded(
                  child: EditProductDateButton(
                    label: 'Starts'.tr,
                    value: controller.promotionStartsAt,
                    locked: terms.isLocked('promotion_starts_at'),
                    onTap: () => _pickDate(context, start: true),
                    onClear: () => controller.setPromotionStart(null),
                  ),
                ),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: EditProductDateButton(
                    label: 'Ends'.tr,
                    value: controller.promotionEndsAt,
                    locked: terms.isLocked('promotion_ends_at'),
                    onTap: () => _pickDate(context, start: false),
                    onClear: () => controller.setPromotionEnd(null),
                  ),
                ),
              ],
            ),
            UIHelper.verticalSpace(8.h),
            EditProductTextField(
              controller: controller.promoTitle,
              hint: 'Promotion title (optional)'.tr,
              maxLength: 120,
              locked: terms.isLocked('promo_title'),
            ),
            UIHelper.verticalSpace(8.h),

            EditProductSectionLabel('Description'.tr),
            EditProductTextField(
              controller: controller.marketingDescription,
              hint: 'Marketing description (optional)'.tr,
              maxLength: 1000,
              maxLines: 4,
              locked: terms.isLocked('marketing_description'),
            ),
            UIHelper.verticalSpace(8.h),

            EditProductSectionLabel('Placement'.tr),
            DropdownButtonFormField<String?>(
              initialValue: validCategory,
              isExpanded: true,
              decoration: editProductInputDecoration(context, 'Category'.tr),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text('No category'.tr)),
                for (final c in categories)
                  DropdownMenuItem<String?>(
                    value: c.id,
                    child: Text(c.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: terms.isLocked('website_category_id') ? null : controller.setCategory,
            ),
            UIHelper.verticalSpace(10.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.displayOrder,
                    enabled: !terms.isLocked('display_order'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: editProductInputDecoration(context, 'Display order'.tr),
                  ),
                ),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      'Featured'.tr,
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
                    ),
                    value: controller.isFeatured,
                    activeTrackColor: primaryOrange,
                    onChanged: terms.isLocked('is_featured') ? null : controller.setFeatured,
                  ),
                ),
              ],
            ),
            if (error != null) ...[
              UIHelper.verticalSpace(12.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: errorRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: errorRed, size: 18.sp),
                    UIHelper.horizontalSpace(8.w),
                    Expanded(
                      child: Text(
                        error,
                        style: TextStyle(fontSize: 12.5.sp, color: errorRed),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            UIHelper.verticalSpace(18.h),
            GradientButton(
              label: 'Save changes'.tr,
              height: 50,
              isLoading: controller.isSaving,
              onPressed: () => _save(context),
            ),
          ],
        ),
      ),
    );
  }
}
