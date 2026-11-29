import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Placeholder blocks in the dashboard's layout while the first load runs.
class SupplierDashboardSkeleton extends StatelessWidget {
  const SupplierDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(double height, {double radius = 20}) => Container(
          height: height,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius.r)),
        );

    return Shimmer.fromColors(
      baseColor: AppColorsTheme.shimmerBase(context),
      highlightColor: AppColorsTheme.shimmerHighlight(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          block(200.h),
          UIHelper.verticalSpace(24.h),
          SizedBox(width: 140.w, child: block(16.h, radius: 6)),
          UIHelper.verticalSpace(12.h),
          block(230.h),
          UIHelper.verticalSpace(24.h),
          SizedBox(width: 120.w, child: block(16.h, radius: 6)),
          UIHelper.verticalSpace(12.h),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) UIHelper.horizontalSpace(10.w),
                Expanded(child: block(114.h, radius: 22)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Full-width card when the dashboard could not load at all.
class SupplierDashboardErrorCard extends StatelessWidget {
  /// Server reason; a generic line when empty.
  final String message;
  final VoidCallback onRetry;

  const SupplierDashboardErrorCard({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
      decoration: DashboardCardDecoration.of(context),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(color: errorRed.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(Icons.cloud_off_rounded, color: errorRed, size: 28.sp),
          ),
          UIHelper.verticalSpace(12.h),
          Text(
            'supplier_dashboard_error'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          Text(
            message.trim().isEmpty ? 'supplier_dashboard_error_msg'.tr : message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
          ),
          UIHelper.verticalSpace(18.h),
          GradientButton(label: 'retry'.tr, trailingIcon: Icons.refresh_rounded, height: 46.h, onPressed: onRetry),
        ],
      ),
    );
  }
}

/// Compact card for one section that failed while the rest loaded.
class SupplierInlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const SupplierInlineError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: DashboardCardDecoration.of(context),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: errorRed, size: 20.sp),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
            child: Text('retry'.tr, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
