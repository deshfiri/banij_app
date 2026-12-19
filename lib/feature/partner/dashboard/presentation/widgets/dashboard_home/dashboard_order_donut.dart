import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_order_stages.dart';
import 'dashboard_motion.dart';

/// The donut of orders by stage with the total in the middle, and a legend
/// with each stage's count beside it. Stages without orders are left out.
///
/// [progress] (0–1) plays the entrance: the stages sweep in clockwise over
/// a faint ring, each warming from the ring's tone to its own colour and
/// settling to full width; its legend row slides in and counts up with it,
/// and the total counts up in the middle. 1 shows the finished chart.
class DashboardOrderDonut extends StatelessWidget {
  final DashboardOrderStages orders;
  final double progress;

  const DashboardOrderDonut({super.key, required this.orders, this.progress = 1});

  /// Colour of a stage, following the order status colours.
  static Color colorOf(String key) => switch (key) {
        DashboardOrderStage.pending || 'awaiting_processing' => primaryOrange,
        DashboardOrderStage.processing || 'confirmed' => infoBlue,
        DashboardOrderStage.shipped || 'in_delivery' || 'in_transit' => purpleAccent,
        DashboardOrderStage.delivered || 'completed' => successGreen,
        DashboardOrderStage.returned => warningYellow,
        DashboardOrderStage.cancelled || 'canceled' => errorRed,
        _ => textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final track = isDark ? darkSurfaceRaised : lightSurfaceRaised;
    final shown = orders.stages.where((s) => s.count > 0).toList();
    final total = shown.fold<int>(0, (sum, s) => sum + s.count);
    final size = 124.w;
    final ring = size * 0.16;

    // How much of the ring is drawn, and how far each stage has got.
    final sweep = motionStep(progress, 0.05, 0.75, Curves.easeInOutCubic);
    final reveals = <double>[];
    var start = 0.0;
    for (final stage in shown) {
      final share = stage.count / total;
      reveals.add(((sweep - start) / share).clamp(0.0, 1.0));
      start += share;
    }

    final sections = <PieChartSectionData>[];
    var drawn = 0.0;
    for (var i = 0; i < shown.length; i++) {
      final reveal = reveals[i];
      if (reveal <= 0) continue;
      drawn += shown[i].count * reveal;
      sections.add(PieChartSectionData(
        value: shown[i].count * reveal,
        color: Color.lerp(track, colorOf(shown[i].key), Curves.easeOut.transform(reveal)),
        radius: ring * (0.8 + 0.2 * Curves.easeOutBack.transform(reveal)),
        showTitle: false,
      ));
    }
    // The part still to come: the faint ring the stages sweep over.
    if (total == 0 || total - drawn > 0.001) {
      sections.add(PieChartSectionData(
        value: total == 0 ? 1 : total - drawn,
        color: track,
        radius: ring * 0.8,
        showTitle: false,
      ));
    }

    return Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sectionsSpace: sections.length > 1 ? 2 : 0,
                  centerSpaceRadius: size * 0.32,
                  pieTouchData: PieTouchData(enabled: false),
                  sections: sections,
                ),
                // Every frame of the entrance is drawn as given.
                swapAnimationDuration: Duration.zero,
              ),
              Opacity(
                opacity: motionStep(progress, 0, 0.3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(orders.placed * motionStep(progress, 0.1, 0.8)).round()}',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    Text(
                      'orders'.tr,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        UIHelper.horizontalSpace(16.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < shown.length; i++)
                _LegendRow(
                  stage: shown[i],
                  color: Color.lerp(track, colorOf(shown[i].key), Curves.easeOut.transform(reveals[i]))!,
                  // In quickly once its stage starts drawing.
                  shown: Curves.easeOutCubic.transform((reveals[i] * 3).clamp(0.0, 1.0)),
                  count: (shown[i].count * reveals[i]).round(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final DashboardOrderStage stage;
  final Color color;

  /// Entrance, 0–1: fades and slides in from the right.
  final double shown;

  /// The count so far (the stage's count once drawn).
  final int count;

  const _LegendRow({required this.stage, required this.color, required this.shown, required this.count});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: Offset(10.w * (1 - shown), 0),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 3.5.h),
          child: Row(
            children: [
              Container(
                width: 9.w,
                height: 9.w,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3.r)),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  stage.label.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(6.w),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
