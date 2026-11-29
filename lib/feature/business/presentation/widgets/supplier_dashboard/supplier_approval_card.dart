import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// Application status card matching screenshot:
/// Header: "Application status" + status badge pill ([✓ Approved])
/// Body: "What happens next", description, and action button ("Product listings").
class SupplierApprovalCard extends StatelessWidget {
  final SupplierApprovalState state;

  /// The API's status label ("KYC pending"); the state's title otherwise.
  final String? statusLabel;
  final VoidCallback onOpenApplication;
  final VoidCallback onViewHistory;

  const SupplierApprovalCard({
    super.key,
    required this.state,
    required this.statusLabel,
    required this.onOpenApplication,
    required this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    final label = (statusLabel ?? '').trim();

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Application status + Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'application_status'.tr,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              if (label.isNotEmpty) ...[
                ToneBadge(label: label, tone: state.tone),
              ] else ...[
                ToneBadge(label: state.titleKey.tr, tone: state.tone),
              ],
            ],
          ),
          UIHelper.verticalSpace(12.h),
          Divider(color: AppColorsTheme.borderColor(context), height: 1),
          UIHelper.verticalSpace(14.h),

          // What happens next
          Text(
            'What happens next'.tr,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(4.h),
          Text(
            state.messageKey.tr,
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.45,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
          UIHelper.verticalSpace(16.h),
          if (state.action != SupplierApprovalAction.none) ...[
            _action(context),
          ] else ...[
            SizedBox(
              width: 140.w,
              child: GradientButton(
                label: 'Product listings'.tr,
                onPressed: onOpenApplication,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    final label = (state.actionLabelKey ?? 'open_application').tr;
    if (state.action == SupplierApprovalAction.openApplication) {
      return SizedBox(
        width: 160.w,
        child: GradientButton(
          label: label,
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: onOpenApplication,
        ),
      );
    }
    return SizedBox(
      width: 160.w,
      height: 44.h,
      child: OutlinedButton.icon(
        onPressed: onViewHistory,
        icon: Icon(Icons.history_rounded, size: 16.sp),
        label: Text(label, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800)),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          side: BorderSide(color: primaryOrange.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      ),
    );
  }
}
