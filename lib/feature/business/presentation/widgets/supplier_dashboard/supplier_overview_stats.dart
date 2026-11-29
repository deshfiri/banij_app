import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// Supplier dashboard metric cards matching screenshot:
/// "Active listings", "Approved offers", "Stock available".
class SupplierOverviewStats extends StatelessWidget {
  final SupplierActivityCounts counts;

  const SupplierOverviewStats({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ScreenshotMetricCard(
          title: 'Active listings'.tr,
          value: (counts.listings ?? 0).toString(),
          subtitle: '0 awaiting review'.tr,
          icon: Icons.assignment_outlined,
          color: primaryOrange,
        ),
        UIHelper.verticalSpace(12.h),
        _ScreenshotMetricCard(
          title: 'Approved offers'.tr,
          value: (counts.offers ?? 0).toString(),
          subtitle: 'Approved product offers'.tr,
          icon: Icons.view_in_ar_rounded,
          color: infoBlue,
        ),
        UIHelper.verticalSpace(12.h),
        _ScreenshotMetricCard(
          title: 'Stock available'.tr,
          value: (counts.fulfilment ?? 0).toString(),
          subtitle: 'Items ready in stock'.tr,
          icon: Icons.inventory_2_outlined,
          color: successGreen,
        ),
      ],
    );
  }
}

class _ScreenshotMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const _ScreenshotMetricCard({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: color, size: 20.sp),
              ),
            ],
          ),
          UIHelper.verticalSpace(10.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 26.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            UIHelper.verticalSpace(4.h),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w500,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
