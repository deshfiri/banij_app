import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_spend_summary.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// The overview screen's four headline figures: total paid, this month,
/// the monthly average and the highest month.
class OverviewStatTiles extends StatelessWidget {
  final DashboardSpendSummary summary;

  const OverviewStatTiles({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final latest = summary.latest;
    final peak = summary.hasSpend ? summary.peakMonth : null;
    final months = summary.months;
    final gap = SizedBox(width: 12.w);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      child: Column(
        children: [
          Row(
            children: [
              _StatTile(
                icon: Icons.account_balance_wallet_rounded,
                color: primaryOrange,
                label: 'Total paid'.tr,
                value: summary.totalFormatted.isEmpty ? '৳0.00' : summary.totalFormatted,
                caption: months == null ? 'Settled payments'.tr : 'dash_last_months'.trParams({'months': '$months'}),
              ),
              gap,
              _StatTile(
                icon: Icons.calendar_month_rounded,
                color: infoBlue,
                label: 'dash_this_month'.tr,
                value: latest?.formatted ?? '৳0.00',
                caption: latest?.label ?? '—',
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _StatTile(
                icon: Icons.insights_rounded,
                color: purpleAccent,
                label: 'dash_monthly_average'.tr,
                value: summary.averageFormatted,
                caption: 'dash_per_month'.tr,
              ),
              gap,
              _StatTile(
                icon: Icons.trending_up_rounded,
                color: successGreen,
                label: 'dash_highest_month'.tr,
                value: peak?.formatted ?? '৳0.00',
                caption: peak?.label ?? '—',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String caption;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: DashboardCardDecoration.of(context, radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28.w,
                  height: 28.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Icon(icon, size: 16.sp, color: color),
                ),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: muted),
                  ),
                ),
              ],
            ),
            UIHelper.verticalSpace(10.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ),
            UIHelper.verticalSpace(2.h),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}
