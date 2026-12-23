import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/new_coupon_controller.dart';
import '../partner_ui.dart';
import 'coupon_date_time_sheet.dart';
import 'new_coupon_text_field.dart';

/// Limits section: when the coupon runs, how often it can be used and the
/// smallest order it works on. Blank limits mean none.
class NewCouponLimitFields extends StatelessWidget {
  const NewCouponLimitFields({super.key});

  Future<void> _pickStart(BuildContext context) async {
    final c = context.read<NewCouponController>();
    final today = DateUtils.dateOnly(DateTime.now());
    // A coupon being edited can keep a start that has passed.
    final current = DateUtils.dateOnly(c.startsAt);
    final picked = await CouponDateTimeSheet.show(
      context,
      title: 'Starts'.tr,
      initial: c.startsAt,
      earliest: current.isBefore(today) ? current : today,
      otherEnd: c.endsAt,
    );
    if (picked != null) c.setStartsAt(picked);
  }

  Future<void> _pickEnd(BuildContext context) async {
    final c = context.read<NewCouponController>();
    final picked = await CouponDateTimeSheet.show(
      context,
      title: 'Ends'.tr,
      initial: c.endsAt,
      earliest: c.startsAt.add(const Duration(minutes: 1)),
      otherEnd: c.startsAt,
      tooEarlyMessage: 'The coupon must end after it starts.'.tr,
    );
    if (picked != null) c.setEndsAt(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<NewCouponController>();
    final (startsAt, endsAt) =
        context.select<NewCouponController, (DateTime, DateTime)>((c) => (c.startsAt, c.endsAt));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _DateTimeField(label: 'Starts'.tr, value: startsAt, onTap: () => _pickStart(context))),
            UIHelper.horizontalSpace(10.w),
            Expanded(child: _DateTimeField(label: 'Ends'.tr, value: endsAt, onTap: () => _pickEnd(context))),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _limitField('Total uses', c.totalUses)),
            UIHelper.horizontalSpace(10.w),
            Expanded(child: _limitField('Uses per customer', c.usesPerCustomer)),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        NewCouponTextField(
          label: 'Minimum order',
          controller: c.minimumOrder,
          hint: 'No minimum',
          symbol: '৳',
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          formatters: NewCouponTextField.moneyFormatters,
          validator: NewCouponRules.minimumOrder,
        ),
      ],
    );
  }

  Widget _limitField(String label, TextEditingController controller) => NewCouponTextField(
        label: label,
        controller: controller,
        hint: 'No limit',
        keyboard: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly],
        validator: NewCouponRules.limit,
      );
}

/// A date over its time, beside a calendar icon; tap to change.
class _DateTimeField extends StatelessWidget {
  final String label;
  final DateTime value;
  final VoidCallback onTap;

  const _DateTimeField({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10.r);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomFieldLabel(label: label),
        Material(
          color: AppColorsTheme.inputFill(context),
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 9.h),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColorsTheme.borderColor(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: primaryOrange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                    child: Icon(Icons.calendar_month_rounded, size: 16.sp, color: primaryOrange),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            PartnerUi.date(value),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColorsTheme.textMainColor(context),
                            ),
                          ),
                        ),
                        Text(
                          DateFormat('h:mm a').format(value),
                          maxLines: 1,
                          style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
