import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_order_stages.dart';
import '../dashboard_card_decoration.dart';
import '../quick_access_section_widget.dart';
import 'dashboard_order_donut.dart';
import 'dashboard_motion.dart';
import 'dashboard_order_rate_row.dart';

/// "Orders by stage": how many orders were placed, a donut of where they
/// stand now, and the delivery, cancellation and return rates.
///
/// Animates in when a third of the card is on screen, each time its screen
/// is opened: the donut sweeps in (see [DashboardOrderDonut]), then the
/// rates count up and fill. Skipped when the system asks for reduced
/// motion.
class DashboardOrderStagesSection extends StatelessWidget {
  final DashboardOrderStages orders;
  final VoidCallback onOrders;

  const DashboardOrderStagesSection({super.key, required this.orders, required this.onOrders});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(title: 'dash_orders_title'.tr, actionLabel: 'hub_all_orders'.tr, onAction: onOrders),
          UIHelper.verticalSpace(10.h),
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 6.h),
            decoration: DashboardCardDecoration.of(context, radius: 22),
            child: orders.placed > 0 ? _animated(context) : const _NoOrders(),
          ),
        ],
      ),
    );
  }

  Widget _animated(BuildContext context) {
    final noMotion = MediaQuery.disableAnimationsOf(context);
    return AnimateIfVisible(
      // Per open screen and per figures, so it plays on every visit and
      // again when the figures change.
      key: ValueKey(('dashboard-order-stages', ModalRoute.of(context), orders.placed)),
      duration: const Duration(milliseconds: 1600),
      visibleFraction: 0.35,
      builder: (context, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) => _OrdersContent(orders: orders, progress: noMotion ? 1 : animation.value),
      ),
    );
  }
}

class _OrdersContent extends StatelessWidget {
  final DashboardOrderStages orders;

  /// Entrance, 0–1.
  final double progress;

  const _OrdersContent({required this.orders, required this.progress});

  @override
  Widget build(BuildContext context) {
    final divider = Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'dash_orders_subtitle'.trParams({'count': '${orders.placed}'}),
          style: TextStyle(fontSize: 12.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
        ),
        UIHelper.verticalSpace(14.h),
        DashboardOrderDonut(orders: orders, progress: progress),
        UIHelper.verticalSpace(14.h),
        divider,
        DashboardOrderRateRow(
          title: 'dash_delivery_success'.tr,
          caption: 'dash_delivered_of'.trParams({'done': '${orders.delivered}', 'total': '${orders.finished}'}),
          rate: orders.deliveryRate,
          color: successGreen,
          progress: motionStep(progress, 0.6, 0.95),
        ),
        divider,
        DashboardOrderRateRow(
          title: 'dash_stage_cancelled'.tr,
          caption: 'dash_cancelled_of'.trParams({'done': '${orders.cancelled}', 'total': '${orders.placed}'}),
          rate: orders.cancelRate,
          color: errorRed,
          progress: motionStep(progress, 0.68, 1),
        ),
        divider,
        DashboardOrderRateRow(
          title: 'dash_stage_returned'.tr,
          caption: 'dash_returned_of'.trParams({'done': '${orders.returned}', 'total': '${orders.finished}'}),
          rate: orders.returnRate,
          color: warningYellow,
          progress: motionStep(progress, 0.76, 1),
        ),
      ],
    );
  }
}

class _NoOrders extends StatelessWidget {
  const _NoOrders();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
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
            child: Icon(Icons.donut_large_rounded, size: 26.sp, color: primaryOrange),
          ),
          UIHelper.verticalSpace(12.h),
          Text(
            'dash_no_orders'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
