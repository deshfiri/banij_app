import 'dart:math' as math;

import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_order_stages.dart';
import '../../../model/dashboard_spend_summary.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import 'dashboard_motion.dart';

/// The home tab's short "Spending overview": the total paid with a small
/// bar per month, then the order counts. "Details" (or a tap on the card)
/// opens the full view.
///
/// Animates in once when it first scrolls into view, and again when new
/// figures arrive: the card rises in, the total counts up, the bars grow
/// one after another and the order figures count up. The bars then keep a
/// gentle colour wave going (see [_MiniBars]). Skipped when the system asks
/// for reduced motion.
class DashboardOverviewCard extends StatelessWidget {
  final DashboardSpendSummary spend;

  /// Null hides the orders row.
  final DashboardOrderStages? orders;
  final VoidCallback onDetails;

  const DashboardOverviewCard({super.key, required this.spend, required this.orders, required this.onDetails});

  static const _duration = Duration(milliseconds: 1400);

  @override
  Widget build(BuildContext context) {
    final noMotion = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(title: 'dash_spending_title'.tr, actionLabel: 'dash_details'.tr, onAction: onDetails),
          UIHelper.verticalSpace(5.h),
          AnimateIfVisible(
            // A new key per set of figures plays the animation again.
            key: ValueKey('dashboard-overview-${spend.total}-${spend.points.length}-${orders?.placed}'),
            duration: _duration,
            builder: (context, animation) => AnimatedBuilder(
              animation: animation,
              builder: (context, _) => _AnimatedCard(
                spend: spend,
                orders: orders,
                onDetails: onDetails,
                t: noMotion ? 1 : animation.value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The card at point [t] (0–1) of its entrance.
class _AnimatedCard extends StatelessWidget {
  final DashboardSpendSummary spend;
  final DashboardOrderStages? orders;
  final VoidCallback onDetails;
  final double t;

  const _AnimatedCard({required this.spend, required this.orders, required this.onDetails, required this.t});

  @override
  Widget build(BuildContext context) {
    final orders = this.orders;
    final rise = motionStep(t, 0, 0.35);
    final ordersIn = motionStep(t, 0.5, 0.85);

    return Opacity(
      opacity: rise,
      child: Transform.translate(
        offset: Offset(0, 18.h * (1 - rise)),
        // The shadow sits outside the Material: ink decorations are clipped
        // to the card's own bounds, which would cut it off.
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DashboardCardDecoration.homeRadius.r),
            boxShadow: DashboardCardDecoration.homeShadow(context),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: DashboardCardDecoration.home(context).copyWith(boxShadow: const []),
              child: InkWell(
                onTap: onDetails,
                borderRadius: BorderRadius.circular(DashboardCardDecoration.homeRadius.r),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SpendRow(spend: spend, t: t),
                      if (orders != null) ...[
                        UIHelper.verticalSpace(14.h),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6),
                        ),
                        UIHelper.verticalSpace(12.h),
                        Opacity(
                          opacity: ordersIn,
                          child: Transform.translate(
                            offset: Offset(0, 10.h * (1 - ordersIn)),
                            child: _OrdersRow(orders: orders, count: motionStep(t, 0.55, 1)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Total paid (counting up) and the period on the left; a bar per month
/// (growing in turn) on the right.
class _SpendRow extends StatelessWidget {
  final DashboardSpendSummary spend;
  final double t;

  const _SpendRow({required this.spend, required this.t});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final months = spend.months;
    final caption = !spend.hasSpend
        ? 'No payment history yet'.tr
        : (months == null ? 'Settled payments'.tr : 'dash_last_months'.trParams({'months': '$months'}));
    final counted = motionStep(t, 0.1, 0.7);
    // The server's own text once counted up; the app's figure on the way.
    final total = spend.totalFormatted.isEmpty
        ? '৳0.00'
        : (counted >= 1 || spend.total <= 0 ? spend.totalFormatted : formatTaka(spend.total * counted));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total paid'.tr,
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400, color: muted),
              ),
              UIHelper.verticalSpace(3.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  total,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
              UIHelper.verticalSpace(4.h),
              Opacity(
                opacity: motionStep(t, 0.3, 0.7),
                child: Row(
                  children: [
                    Icon(
                      spend.hasSpend ? Icons.calendar_today_outlined : Icons.info_outline_rounded,
                      size: 12.sp,
                      color: spend.hasSpend ? primaryOrange : errorRed,
                    ),
                    UIHelper.horizontalSpace(4.w),
                    Flexible(
                      child: Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: spend.hasSpend ? FontWeight.w400 : FontWeight.w600,
                          color: spend.hasSpend ? muted : errorRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (spend.points.isNotEmpty) ...[
          UIHelper.horizontalSpace(12.w),
          _MiniBars(points: spend.points, peak: spend.peak, t: t),
        ],
      ],
    );
  }
}

/// A small bar per month, the latest one solid orange with a soft glow; a
/// month with nothing paid is a short red stub.
/// Each bar grows from the baseline a beat after the one before it ([t] is
/// the card's entrance, 0–1).
///
/// Once grown, the bars keep moving: every second a wave of colour runs
/// across them, brightening each in turn, and the current month's glow
/// breathes. The loop runs only while the home tab is showing (it pauses on
/// other tabs and under other screens) and not at all with reduced motion.
/// Stateful only to own that loop's controller.
class _MiniBars extends StatefulWidget {
  final List<DashboardSpendItem> points;
  final double peak;
  final double t;

  const _MiniBars({required this.points, required this.peak, required this.t});

  @override
  State<_MiniBars> createState() => _MiniBarsState();
}

class _MiniBarsState extends State<_MiniBars> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  /// Runs the loop while the tab shows and motion is allowed.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run = Visibility.of(context) && !MediaQuery.disableAnimationsOf(context);
    if (run && !_loop.isAnimating) _loop.repeat();
    if (!run && _loop.isAnimating) _loop.stop();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, _) => _bars(context),
      ),
    );
  }

  Widget _bars(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final points = widget.points;
    final t = widget.t;
    final height = 54.h;
    final last = points.length - 1;
    // Bars start 0.08 apart; the last one finishes as the entrance ends.
    final spread = last <= 0 ? 0.0 : (0.45 / last).clamp(0.0, 0.08);
    // The loop fades in as the entrance finishes.
    final pulse = _loop.isAnimating ? motionStep(t, 0.85, 1) : 0.0;
    // The wave's centre crosses from just before the first bar to just
    // after the last one each second.
    final wave = _loop.value * 1.5 - 0.25;
    final breath = 0.5 - 0.5 * math.cos(2 * math.pi * _loop.value);

    return SizedBox(
      width: 108.w,
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < points.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                child: _bar(
                  empty: points[i].value <= 0,
                  grown: motionStep(t, 0.2 + i * spread, 0.6 + i * spread),
                  full: widget.peak <= 0 ? 4.h : (height * points[i].value / widget.peak).clamp(4.h, height),
                  latest: i == last,
                  glow: i == last ? motionStep(t, 0.75, 1) * (1 + 0.8 * breath * pulse) : 0,
                  highlight: pulse *
                      Curves.easeInOut.transform(
                        (1 - (wave - (last <= 0 ? 0.5 : i / last)).abs() / 0.3).clamp(0.0, 1.0),
                      ),
                  isDark: isDark,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// One bar, [grown] (0–1) of its [full] height; [highlight] (0–1) is how
  /// much the passing wave brightens it, [glow] the current month's glow.
  Widget _bar({
    required bool empty,
    required double grown,
    required double full,
    required bool latest,
    required double glow,
    required double highlight,
    required bool isDark,
  }) {
    final base = isDark ? 0.45 : 0.3;
    final bright = isDark ? 0.85 : 0.75;
    final tone = empty ? errorRed : primaryOrange;
    final gradient = latest && !empty;
    return Container(
      height: full * grown,
      decoration: BoxDecoration(
        color: gradient
            ? null
            : tone.withValues(alpha: latest ? 0.9 : (empty ? base + 0.2 : base) + (bright - base) * highlight),
        gradient: gradient
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(secondaryOrange, Colors.white, 0.35 * highlight)!, primaryOrange],
              )
            : null,
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: glow > 0
            ? [
                BoxShadow(
                  color: tone.withValues(alpha: (0.35 * glow).clamp(0.0, 0.7)),
                  blurRadius: 8.r * glow,
                  offset: Offset(0, 2.h),
                ),
              ]
            : null,
      ),
    );
  }
}

/// Orders placed, delivery success and cancellations side by side, each
/// counted up to its figure as [count] goes from 0 to 1.
class _OrdersRow extends StatelessWidget {
  final DashboardOrderStages orders;
  final double count;

  const _OrdersRow({required this.orders, required this.count});

  @override
  Widget build(BuildContext context) {
    final divider = VerticalDivider(
      width: 1,
      thickness: 1,
      color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6),
    );
    final none = 'dash_not_applicable'.tr;
    final delivery = orders.delivery.rate;
    final cancel = orders.cancellation.rate;

    return IntrinsicHeight(
      child: Row(
        children: [
          _MiniStat(
            value: '${(orders.placed * count).round()}',
            label: 'dash_orders_placed'.tr,
            color: AppColorsTheme.textMainColor(context),
          ),
          divider,
          _MiniStat(
            value: percentText(delivery == null ? null : delivery * count) ?? none,
            label: 'dash_delivery_success'.tr,
            color: successGreen,
          ),
          divider,
          _MiniStat(
            value: percentText(cancel == null ? null : cancel * count) ?? none,
            label: 'dash_stage_cancelled'.tr,
            color: errorRed,
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _MiniStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: color,
                ),
              ),
            ),
            UIHelper.verticalSpace(2.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
