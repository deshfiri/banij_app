import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/accent_bar_card.dart';
import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_dashboard_model.dart';

/// Application status. While the application is in progress: a bar down
/// the left in the status colour, the status title with its badge, the four
/// steps (Registered → Documents → Review → Approved) with the current one
/// marked, "What happens next" and the next action. Once approved it
/// shrinks to a slim "Verified supplier" strip, so the figures below lead.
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
    if (state.isComplete && state.tone == 'success') {
      return const _VerifiedStrip();
    }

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
          if (!state.isComplete) ...[
            UIHelper.verticalSpace(16.h),
            _StepTrack(activeStep: state.activeStep, accent: accent, blocked: state.tone == 'danger'),
          ],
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

/// The four approval steps as dots on a line: done (filled, tick), current
/// (ring in the status colour, or a cross when it was refused) and upcoming
/// (grey).
class _StepTrack extends StatelessWidget {
  final int activeStep;
  final Color accent;
  final bool blocked;

  const _StepTrack({required this.activeStep, required this.accent, required this.blocked});

  @override
  Widget build(BuildContext context) {
    final steps = SupplierApprovalState.stepKeys;
    final muted = AppColorsTheme.textMutedColor(context);
    final track = AppColorsTheme.borderColor(context);
    final dot = 24.w;

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 3,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      color: i <= activeStep ? successGreen : track,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              _dot(context, i, dot, muted),
            ],
          ],
        ),
        UIHelper.verticalSpace(6.h),
        Row(
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: Text(
                  steps[i].tr,
                  textAlign: i == 0
                      ? TextAlign.left
                      : (i == steps.length - 1 ? TextAlign.right : TextAlign.center),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: i == activeStep ? FontWeight.w800 : FontWeight.w600,
                    color: i == activeStep ? accent : (i < activeStep ? AppColorsTheme.textMainColor(context) : muted),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _dot(BuildContext context, int i, double size, Color muted) {
    if (i < activeStep) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: successGreen, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 15.sp, color: Colors.white),
      );
    }
    if (i == activeStep) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          shape: BoxShape.circle,
          border: Border.all(color: accent, width: 2),
        ),
        child: blocked
            ? Icon(Icons.close_rounded, size: 14.sp, color: accent)
            : Center(child: Container(width: 8.w, height: 8.w, decoration: BoxDecoration(color: accent, shape: BoxShape.circle))),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        shape: BoxShape.circle,
        border: Border.all(color: AppColorsTheme.borderColor(context), width: 1.5),
      ),
      child: Text('${i + 1}', style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w800, color: muted)),
    );
  }
}

/// Approved and active: one slim line instead of the full card (the header
/// already carries the status pill).
class _VerifiedStrip extends StatelessWidget {
  const _VerifiedStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [successGreen.withValues(alpha: 0.14), successGreen.withValues(alpha: 0.04)],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: successGreen.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: const BoxDecoration(color: successGreen, shape: BoxShape.circle),
            child: Icon(Icons.verified_rounded, color: Colors.white, size: 20.sp),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'supplier_verified_title'.tr,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  'supplier_verified_msg'.tr,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5.sp, height: 1.3, color: AppColorsTheme.textMutedColor(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
