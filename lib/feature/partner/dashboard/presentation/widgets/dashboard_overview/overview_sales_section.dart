import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_model.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';

/// "Sales & profit": the period's sales placed, orders placed and profit
/// released, as `/dashboard` sends them in `overview`. A figure the server
/// marks unavailable reads "N/A".
class OverviewSalesSection extends StatelessWidget {
  final DashboardOverviewModel overview;

  const OverviewSalesSection({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    final gap = UIHelper.horizontalSpace(8.w);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(title: 'dash_sales_title'.tr),
          UIHelper.verticalSpace(10.h),
          AccentStripCard(
            accentColor: AccentStripCard.accentAt(2),
            radius: 22,
            padding: EdgeInsets.all(10.w),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _SalesFigure(
                    icon: Icons.point_of_sale_rounded,
                    color: primaryOrange,
                    label: 'dash_sales_placed'.tr,
                    metric: overview.salesPlaced,
                  ),
                  gap,
                  _SalesFigure(
                    icon: Icons.shopping_bag_outlined,
                    color: infoBlue,
                    label: 'dash_orders_placed'.tr,
                    metric: overview.ordersPlaced,
                  ),
                  gap,
                  _SalesFigure(
                    icon: Icons.savings_outlined,
                    color: successGreen,
                    label: 'dash_profit_released'.tr,
                    metric: overview.profitReleased,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesFigure extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final DashboardMetricModel? metric;

  const _SalesFigure({required this.icon, required this.color, required this.label, required this.metric});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metric = this.metric;
    final shown = metric != null && metric.available && metric.text.isNotEmpty;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.10 : 0.06),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: color.withValues(alpha: isDark ? 0.22 : 0.14)),
        ),
        child: Column(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17.sp, color: color),
            ),
            UIHelper.verticalSpace(10.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                shown ? metric.text : 'dash_not_applicable'.tr,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: shown ? AppColorsTheme.textMainColor(context) : AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
            UIHelper.verticalSpace(3.h),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5.sp,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
