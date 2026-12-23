import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/custom_dropdown_field.dart';
import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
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
        context.select<NewCouponController, (CouponDiscountType, CouponScope)>((c) => (c.discountType, c.scope));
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
          itemLabelBuilder: (scope) => scope.label.tr,
          onChanged: (scope) {
            if (scope != null) c.setScope(scope);
          },
        ),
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
