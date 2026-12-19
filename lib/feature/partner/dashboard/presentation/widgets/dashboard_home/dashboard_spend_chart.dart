import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../model/dashboard_spend_summary.dart';

/// Monthly payments as bars, the latest month in full brand colour. A month
/// with nothing paid shows as a short red stub, so it isn't lost. Touch a
/// bar for its amount as the server formats it.
class DashboardSpendChart extends StatelessWidget {
  final List<DashboardSpendItem> points;
  final double peak;

  const DashboardSpendChart({super.key, required this.points, required this.peak});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);
    final step = _niceStep(peak / 4);
    final maxY = step * 4;
    final last = points.length - 1;
    // Nothing paid at all: the axis shows only ৳0 rather than a made-up scale.
    final empty = peak <= 0;
    final stub = maxY * 0.05;
    final labelStyle = TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: muted);

    return SizedBox(
      height: 160.h,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6),
              strokeWidth: 0.8,
              dashArray: [4, 4],
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38.w,
                interval: step,
                getTitlesWidget: (value, meta) => empty && value > 0
                    ? const SizedBox.shrink()
                    : SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 6.w,
                        child: Text(_compact(value), style: labelStyle.copyWith(fontWeight: FontWeight.w500)),
                      ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24.h,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i > last) return const SizedBox.shrink();
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 6.h,
                    child: Text(
                      points[i].label,
                      style: labelStyle.copyWith(
                        color: i == last ? AppColorsTheme.textMainColor(context) : muted,
                        fontWeight: i == last ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => isDark ? darkSurfaceRaised : textMain,
              tooltipRoundedRadius: 8.r,
              tooltipPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
              getTooltipItem: (group, _, _, _) {
                final point = points[group.x];
                return BarTooltipItem(
                  '${point.label}\n',
                  TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: Colors.white70),
                  children: [
                    TextSpan(
                      text: point.formatted,
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i <= last; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: points[i].value > 0 ? points[i].value : stub,
                    width: 18.w,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(6.r)),
                    gradient: i == last && points[i].value > 0
                        ? const LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [primaryOrange, secondaryOrange],
                          )
                        : null,
                    color: points[i].value <= 0
                        ? errorRed.withValues(alpha: i == last ? 0.9 : (isDark ? 0.6 : 0.5))
                        : (i == last ? null : primaryOrange.withValues(alpha: isDark ? 0.45 : 0.32)),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.06),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// A round step for the axis (1, 2, 2.5 or 5 × a power of ten) at least
  /// [rough].
  static double _niceStep(double rough) {
    if (rough <= 0) return 1;
    final magnitude = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
    for (final factor in const [1.0, 2.0, 2.5, 5.0, 10.0]) {
      if (factor * magnitude >= rough) return factor * magnitude;
    }
    return 10 * magnitude;
  }

  /// Axis tick: ৳0, ৳500, ৳4k, ৳12.5k, ৳1.2M.
  static String _compact(double value) {
    String trim(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    if (value >= 1000000) return '৳${trim(value / 1000000)}M';
    if (value >= 1000) return '৳${trim(value / 1000)}k';
    return '৳${trim(value)}';
  }
}
