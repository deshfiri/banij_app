import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_order_stages.dart';

/// One rate under the orders donut ("Delivery success · 26 delivered of 28
/// finished deliveries · 92.9%") with a thin bar for the share. A null
/// [rate] (nothing to divide by) reads "N/A" with an empty bar.
///
/// [progress] (0–1) counts the figure up and fills the bar with it; 1
/// shows the rate as it is.
class DashboardOrderRateRow extends StatelessWidget {
  final String title;
  final String caption;
  final double? rate;
  final Color color;
  final double progress;

  const DashboardOrderRateRow({
    super.key,
    required this.title,
    required this.caption,
    required this.rate,
    required this.color,
    this.progress = 1,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final full = this.rate;
    final rate = full == null ? null : full * progress;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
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
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      caption,
                      style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Text(
                percentText(rate) ?? 'dash_not_applicable'.tr,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: rate == null ? AppColorsTheme.textMutedColor(context) : color,
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: rate ?? 0,
              minHeight: 5.h,
              color: color,
              backgroundColor: color.withValues(alpha: isDark ? 0.16 : 0.12),
            ),
          ),
        ],
      ),
    );
  }
}
