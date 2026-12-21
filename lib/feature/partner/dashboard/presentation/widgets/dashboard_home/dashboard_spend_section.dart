import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_spend_summary.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import 'dashboard_empty_notice.dart';
import 'dashboard_spend_breakdown.dart';
import 'dashboard_spend_chart.dart';

/// "Spending overview": the latest month, the monthly bars and the split by
/// purpose. With nothing paid yet the months still show, each as a red
/// stub, over a red "No payment history yet" note; the short empty state
/// is only for when `/dashboard` sent no months at all.
class DashboardSpendSection extends StatelessWidget {
  final DashboardSpendSummary summary;
  final VoidCallback onReceipts;

  const DashboardSpendSection({super.key, required this.summary, required this.onReceipts});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(title: 'dash_spending_title'.tr, actionLabel: 'Receipts'.tr, onAction: onReceipts),
          UIHelper.verticalSpace(10.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: DashboardCardDecoration.home(context, radius: 22),
            child: summary.hasSpend || summary.points.isNotEmpty ? _SpendContent(summary: summary) : const _NoSpend(),
          ),
        ],
      ),
    );
  }
}

class _SpendContent extends StatelessWidget {
  final DashboardSpendSummary summary;

  const _SpendContent({required this.summary});

  @override
  Widget build(BuildContext context) {
    final latest = summary.points.isEmpty ? null : summary.points.last;
    final months = summary.months;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    latest == null ? 'Total paid'.tr : 'dash_paid_in'.trParams({'month': latest.label}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                  UIHelper.verticalSpace(3.h),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      latest?.formatted ?? summary.totalFormatted,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (months != null) _PeriodChip(label: 'dash_last_months'.trParams({'months': '$months'})),
          ],
        ),
        if (summary.points.isNotEmpty) ...[
          UIHelper.verticalSpace(16.h),
          DashboardSpendChart(points: summary.points, peak: summary.peak),
        ],
        UIHelper.verticalSpace(14.h),
        Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6)),
        UIHelper.verticalSpace(14.h),
        if (!summary.hasSpend)
          DashboardEmptyNotice(
            icon: Icons.receipt_long_rounded,
            title: 'No payment history yet'.tr,
            body: 'dash_no_spend_body'.tr,
          )
        else ...[
          Text(
            'What it went on'.tr,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(10.h),
          DashboardSpendBreakdown(summary: summary),
        ],
      ],
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;

  const _PeriodChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 12.sp, color: primaryOrange),
          UIHelper.horizontalSpace(5.w),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: primaryOrange),
          ),
        ],
      ),
    );
  }
}

class _NoSpend extends StatelessWidget {
  const _NoSpend();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.receipt_long_rounded, size: 26.sp, color: primaryOrange),
          ),
          UIHelper.verticalSpace(12.h),
          Text(
            'No payment history yet'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(4.h),
          Text(
            'dash_no_spend_body'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, height: 1.45, color: AppColorsTheme.textMutedColor(context)),
          ),
        ],
      ),
    );
  }
}
