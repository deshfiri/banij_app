import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_coupon_model.dart';
import '../../controllers/new_coupon_controller.dart';
import '../partner_ui.dart';
import '../website_coupons/coupon_offer_stub.dart';
import '../website_settings/settings_store_controls.dart' show SettingsSwitchRow;

/// Summary section: the coupon as a ticket while it is being filled in, its
/// dates and limits, and whether it is switched on.
class NewCouponSummary extends StatelessWidget {
  const NewCouponSummary({super.key});

  static String _orNoLimit(TextEditingController field) =>
      field.text.trim().isEmpty ? 'No limit'.tr : field.text.trim();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<NewCouponController>();
    final divider = Divider(height: 18.h, color: AppColorsTheme.borderColor(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TicketPreview(coupon: c.preview, runLabel: c.runLabel),
        UIHelper.verticalSpace(16.h),
        _SummaryRow(icon: Icons.play_circle_outline_rounded, label: 'Starts'.tr, value: PartnerUi.dateTime(c.startsAt)),
        divider,
        _SummaryRow(icon: Icons.event_busy_outlined, label: 'Ends'.tr, value: PartnerUi.dateTime(c.endsAt)),
        divider,
        _SummaryRow(icon: Icons.groups_outlined, label: 'Total uses'.tr, value: _orNoLimit(c.totalUses)),
        divider,
        _SummaryRow(
          icon: Icons.person_outline_rounded,
          label: 'Uses per customer'.tr,
          value: _orNoLimit(c.usesPerCustomer),
        ),
        Divider(height: 28.h, color: AppColorsTheme.borderColor(context)),
        SettingsSwitchRow(
          icon: Icons.power_settings_new_rounded,
          color: successGreen,
          title: 'Switched on'.tr,
          subtitle: 'Customers can use it between its start and end dates.'.tr,
          value: c.isActive,
          busy: false,
          onChanged: c.setActive,
        ),
      ],
    );
  }
}

/// The offer stub from the coupons list beside what the coupon applies to.
class _TicketPreview extends StatelessWidget {
  static const double _radius = 14;

  final WebsiteCouponModel coupon;
  final String runLabel;

  const _TicketPreview({required this.coupon, required this.runLabel});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);

    return Container(
      constraints: BoxConstraints(minHeight: 112.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(_radius.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CouponOfferStub(coupon: coupon, isRunning: coupon.isActive, radius: _radius - 1),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Applies to'.tr, style: TextStyle(fontSize: 10.5.sp, color: muted)),
                    Text(
                      coupon.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      coupon.minOrderText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5.sp, color: muted),
                    ),
                    UIHelper.verticalSpace(8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: primaryOrange.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.timelapse_rounded, size: 12.sp, color: primaryOrange),
                          UIHelper.horizontalSpace(4.w),
                          Flexible(
                            child: Text(
                              runLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w800, color: primaryOrange),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: muted),
        UIHelper.horizontalSpace(8.w),
        Expanded(child: Text(label, style: TextStyle(fontSize: 12.5.sp, color: muted))),
        UIHelper.horizontalSpace(8.w),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w800,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
      ],
    );
  }
}
