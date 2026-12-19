import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_model.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';

/// "Sales & profit": the period's sales placed, orders placed and profit
/// released, as `/dashboard` sends them in `overview`. A figure the server
/// marks unavailable reads "N/A".
class OverviewSalesSection extends StatelessWidget {
  final DashboardOverviewModel overview;

  const OverviewSalesSection({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    final divider = VerticalDivider(
      width: 1,
      thickness: 1,
      color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(title: 'dash_sales_title'.tr),
          UIHelper.verticalSpace(10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
            decoration: DashboardCardDecoration.of(context, radius: 22),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _SalesFigure(
                    icon: Icons.point_of_sale_rounded,
                    color: primaryOrange,
                    label: 'dash_sales_placed'.tr,
                    metric: overview.salesPlaced,
                  ),
                  divider,
                  _SalesFigure(
                    icon: Icons.shopping_bag_outlined,
                    color: infoBlue,
                    label: 'dash_orders_placed'.tr,
                    metric: overview.ordersPlaced,
                  ),
                  divider,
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
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(10.r),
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
