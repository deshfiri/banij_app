import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color.dart';
import '../feature/shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// One tab of [SegmentedPillTabs].
class SegmentedPillTab {
  final String label;
  final IconData? icon;

  const SegmentedPillTab({required this.label, this.icon});
}

/// Equal-width tabs on a card-style track, with an orange pill (the dashboard
/// hero's gradient) behind the selected one.
///
/// The pill slides to [selectedIndex]. Give [position] (a fractional tab
/// index, e.g. a TabController's animation value) to have it follow a swipe
/// instead.
class SegmentedPillTabs extends StatelessWidget {
  final List<SegmentedPillTab> tabs;
  final int selectedIndex;
  final double? position;
  final ValueChanged<int> onSelected;

  const SegmentedPillTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.position,
  });

  @override
  Widget build(BuildContext context) {
    final count = tabs.length;
    final at = (position ?? selectedIndex.toDouble()).clamp(0.0, (count - 1).toDouble());
    final alignment = Alignment(count == 1 ? 0 : -1 + 2 * at / (count - 1), 0);
    final pillRadius = BorderRadius.circular((DashboardCardDecoration.homeRadius - 4).r);
    final pill = FractionallySizedBox(
      widthFactor: 1 / count,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [heroHomeStart, heroHomeEnd],
          ),
          borderRadius: pillRadius,
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: 0.28),
              blurRadius: 8.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );

    return Container(
      height: 48.h,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(4.r),
      decoration: DashboardCardDecoration.of(context, radius: DashboardCardDecoration.homeRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (position == null)
            AnimatedAlign(
              alignment: alignment,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: pill,
            )
          else
            Align(alignment: alignment, child: pill),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: _PillTab(
                    tab: tabs[i],
                    isSelected: i == selectedIndex,
                    radius: pillRadius,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Icon and label of one tab; the pill behind it marks the selection.
class _PillTab extends StatelessWidget {
  final SegmentedPillTab tab;
  final bool isSelected;
  final BorderRadius radius;
  final VoidCallback onTap;

  const _PillTab({required this.tab, required this.isSelected, required this.radius, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final icon = tab.icon;

    return Semantics(
      button: true,
      selected: isSelected,
      label: tab.label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16.sp, color: isSelected ? Colors.white : primaryOrange),
                  SizedBox(width: 6.w),
                ],
                Flexible(
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
