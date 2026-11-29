import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/accent_bar_card.dart';
import '../../../../../common_widget/gradient_button.dart';
import '../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_dashboard_model.dart';

/// Application status card: a bar down the left in the status colour, the
/// status title with its badge, "What happens next" and, when the status
/// has one, the next action as a full-width button.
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

  IconData get _icon {
    if (state.tone == 'danger') return Icons.gpp_bad_outlined;
    if (state.isComplete) return Icons.verified_rounded;
    return Icons.assignment_turned_in_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final (accent, _) = ToneBadge.styleFor(state.tone);
    final label = (statusLabel ?? '').trim();

    return AccentBarCard(
      barColor: accent,
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(_icon, color: accent, size: 22.sp),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'application_status'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      state.titleKey.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              ToneBadge(label: label.isNotEmpty ? label : state.titleKey.tr, tone: state.tone),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          Divider(color: AppColorsTheme.borderColor(context), height: 1, thickness: 1),
          UIHelper.verticalSpace(14.h),
          Text(
            'what_happens_next'.tr,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(4.h),
          Text(
            state.messageKey.tr,
            style: TextStyle(
              fontSize: 12.5.sp,
              height: 1.45,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
          if (state.action != SupplierApprovalAction.none) ...[
            UIHelper.verticalSpace(16.h),
            _action(),
          ],
        ],
      ),
    );
  }

  Widget _action() {
    final label = (state.actionLabelKey ?? 'open_application').tr;
    if (state.action == SupplierApprovalAction.openApplication) {
      return GradientButton(
        label: label,
        trailingIcon: Icons.arrow_forward_rounded,
        height: 46.h,
        fontSize: 14.sp,
        onPressed: onOpenApplication,
      );
    }
    return SizedBox(
      height: 46.h,
      child: OutlinedButton.icon(
        onPressed: onViewHistory,
        icon: Icon(Icons.history_rounded, size: 18.sp),
        label: Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800)),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          side: BorderSide(color: primaryOrange.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        ),
      ),
    );
  }
}
