import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// Approval progress for a supplier who cannot trade yet: status badge,
/// a four-step tracker (Registered → Documents → Review → Approved), what
/// the status means and the next action.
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
    final (accent, _) = ToneBadge.styleFor(state.tone);
    final label = (statusLabel ?? '').trim();

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: DashboardCardDecoration.of(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.verified_user_outlined, color: accent, size: 21.sp),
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
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (label.isNotEmpty) ...[
                UIHelper.horizontalSpace(8.w),
                ToneBadge(label: label, tone: state.tone),
              ],
            ],
          ),
          UIHelper.verticalSpace(18.h),
          _ApprovalStepper(activeStep: state.activeStep, accent: accent),
          UIHelper.verticalSpace(16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 16.sp, color: accent),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: Text(
                    state.messageKey.tr,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      height: 1.45,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (state.action != SupplierApprovalAction.none) ...[
            UIHelper.verticalSpace(16.h),
            _action(context),
          ],
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    final label = (state.actionLabelKey ?? 'open_application').tr;
    if (state.action == SupplierApprovalAction.openApplication) {
      return GradientButton(
        label: label,
        trailingIcon: Icons.arrow_forward_rounded,
        height: 48.h,
        onPressed: onOpenApplication,
      );
    }
    return SizedBox(
      height: 48.h,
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

/// Four nodes joined by lines: done steps green with a tick, the active
/// step in the status colour, upcoming steps muted.
class _ApprovalStepper extends StatelessWidget {
  final int activeStep;
  final Color accent;

  const _ApprovalStepper({required this.activeStep, required this.accent});

  @override
  Widget build(BuildContext context) {
    final steps = SupplierApprovalState.stepKeys;
    final muted = AppColorsTheme.borderColor(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _line(i == 0 ? Colors.transparent : (i <= activeStep ? successGreen : muted))),
                    _node(context, i),
                    Expanded(
                      child: _line(i == steps.length - 1 ? Colors.transparent : (i < activeStep ? successGreen : muted)),
                    ),
                  ],
                ),
                UIHelper.verticalSpace(6.h),
                Text(
                  steps[i].tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: i == activeStep ? FontWeight.w800 : FontWeight.w600,
                    color: i == activeStep ? accent : AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _line(Color color) => Container(height: 2.h, color: color);

  Widget _node(BuildContext context, int index) {
    final size = 26.w;
    if (index < activeStep) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: successGreen, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 15.sp, color: Colors.white),
      );
    }
    final isActive = index == activeStep;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isActive ? accent.withValues(alpha: 0.14) : AppColorsTheme.cardBg(context),
        shape: BoxShape.circle,
        border: Border.all(color: isActive ? accent : AppColorsTheme.borderColor(context), width: 1.6),
      ),
      child: Text(
        '${index + 1}',
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w900,
          color: isActive ? accent : AppColorsTheme.textMutedColor(context),
        ),
      ),
    );
  }
}
