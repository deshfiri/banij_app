import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_order_stages.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import 'dashboard_order_donut.dart';
import 'dashboard_motion.dart';
import 'dashboard_order_rate_row.dart';

/// "Orders by stage": how many orders were placed, a donut of where they
/// stand now, how many are still being handled, and the delivery,
/// cancellation and return rates.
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
          AccentStripCard(
            accentColor: AccentStripCard.neutralOf(context),
            radius: 22,
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 6.h),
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
        _InProgressRow(orders: orders, progress: motionStep(progress, 0.5, 0.9)),
        UIHelper.verticalSpace(14.h),
        divider,
        DashboardOrderRateRow(
          title: 'dash_delivery_success'.tr,
          caption: 'dash_delivered_of'.trParams({
            'done': '${orders.delivery.done}',
            'total': '${orders.delivery.total}',
          }),
          rate: orders.delivery.rate,
          color: successGreen,
          progress: motionStep(progress, 0.6, 0.95),
        ),
        divider,
        DashboardOrderRateRow(
          title: 'dash_stage_cancelled'.tr,
          caption: 'dash_cancelled_of'.trParams({
            'done': '${orders.cancellation.done}',
            'total': '${orders.cancellation.total}',
          }),
          rate: orders.cancellation.rate,
          color: errorRed,
          progress: motionStep(progress, 0.68, 1),
        ),
        divider,
        DashboardOrderRateRow(
          title: 'dash_stage_returned'.tr,
          caption: 'dash_returned_of'.trParams({'done': '${orders.returns.done}', 'total': '${orders.returns.total}'}),
          rate: orders.returns.rate,
          color: warningYellow,
          progress: motionStep(progress, 0.76, 1),
        ),
      ],
    );
  }
}

/// Orders still being handled: awaiting processing and in delivery, each
/// counting up as [progress] goes from 0 to 1.
class _InProgressRow extends StatelessWidget {
  final DashboardOrderStages orders;
  final double progress;

  const _InProgressRow({required this.orders, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress,
      // Both tiles as tall as the taller one when a label wraps.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InProgressTile(
              icon: Icons.hourglass_top_rounded,
              color: primaryOrange,
              label: 'dash_awaiting_processing'.tr,
              count: (orders.awaitingProcessing * progress).round(),
            ),
            UIHelper.horizontalSpace(10.w),
            _InProgressTile(
              icon: Icons.local_shipping_outlined,
              color: purpleAccent,
              label: 'dash_in_delivery'.tr,
              count: (orders.inDelivery * progress).round(),
            ),
          ],
        ),
      ),
    );
  }
}

class _InProgressTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int count;

  const _InProgressTile({required this.icon, required this.color, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: isDark ? 0.28 : 0.18)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16.sp, color: color),
            UIHelper.horizontalSpace(6.w),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
            UIHelper.horizontalSpace(4.w),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ],
        ),
      ),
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
