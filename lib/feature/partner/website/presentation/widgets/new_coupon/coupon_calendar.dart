import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/coupon_date_time_controller.dart';

/// A month at a time, weeks from Monday: the chosen day filled in orange,
/// [otherEnd] (the coupon's other date) outlined, and the days the coupon
/// runs tinted between them. Days before the earliest one are faded.
class CouponCalendar extends StatelessWidget {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// Shorter months still take this many weeks, so the sheet rarely changes
  /// height between months.
  static const _minWeeks = 5;

  final CouponDateTimeController controller;
  final DateTime otherEnd;

  const CouponCalendar({super.key, required this.controller, required this.otherEnd});

  @override
  Widget build(BuildContext context) {
    final month = controller.month;
    final blanks = month.weekday - DateTime.monday;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final weeks = math.max(_minWeeks, ((blanks + daysInMonth) / _weekdays.length).ceil());

    return Column(
      children: [
        Row(
          children: [
            _MonthButton(
              icon: Icons.chevron_left_rounded,
              tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
              onTap: controller.hasPreviousMonth ? controller.showPreviousMonth : null,
            ),
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy').format(month),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ),
            _MonthButton(
              icon: Icons.chevron_right_rounded,
              tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
              onTap: controller.hasNextMonth ? controller.showNextMonth : null,
            ),
          ],
        ),
        UIHelper.verticalSpace(10.h),
        Row(
          children: [
            for (final name in _weekdays)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ),
          ],
        ),
        UIHelper.verticalSpace(4.h),
        for (var week = 0; week < weeks; week++)
          SizedBox(
            height: 38.h,
            child: Row(
              children: [
                for (var column = 0; column < _weekdays.length; column++)
                  Expanded(child: _cell(month, week * _weekdays.length + column - blanks + 1, daysInMonth)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(DateTime month, int number, int daysInMonth) {
    if (number < 1 || number > daysInMonth) return const SizedBox.shrink();
    final day = DateTime(month.year, month.month, number);
    final selected = controller.day;
    final other = DateUtils.dateOnly(otherEnd);
    final (first, last) = selected.isBefore(other) ? (selected, other) : (other, selected);

    return _DayCell(
      day: day,
      isSelected: day == selected,
      isOtherEnd: day == other,
      isToday: DateUtils.isSameDay(day, DateTime.now()),
      bandBefore: day.isAfter(first) && !day.isAfter(last),
      bandAfter: !day.isBefore(first) && day.isBefore(last),
      startsRow: number == 1 || day.weekday == DateTime.monday,
      endsRow: number == daysInMonth || day.weekday == DateTime.sunday,
      onTap: controller.canSelect(day) ? () => controller.selectDay(day) : null,
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final bool isSelected;
  final bool isOtherEnd;
  final bool isToday;

  /// Whether the run's tint covers the left / right half of the cell.
  final bool bandBefore;
  final bool bandAfter;

  /// First / last day in its row, where the tint is rounded off.
  final bool startsRow;
  final bool endsRow;

  /// Null when the day cannot be chosen.
  final VoidCallback? onTap;

  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isOtherEnd,
    required this.isToday,
    required this.bandBefore,
    required this.bandAfter,
    required this.startsRow,
    required this.endsRow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (isOtherEnd || (isToday && onTap != null)) {
      textColor = primaryOrange;
    } else if (onTap == null) {
      textColor = AppColorsTheme.textMutedColor(context).withValues(alpha: 0.45);
    } else {
      textColor = AppColorsTheme.textMainColor(context);
    }

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: isSelected,
      label: DateFormat('d MMMM yyyy').format(day),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _band(show: bandBefore, roundLeft: startsRow)),
                  Expanded(child: _band(show: bandAfter, roundRight: endsRow)),
                ],
              ),
            ),
            Container(
              width: 34.h,
              height: 34.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [heroHomeStart, heroHomeEnd],
                      )
                    : null,
                color: isOtherEnd && !isSelected ? AppColorsTheme.cardBg(context) : null,
                borderRadius: BorderRadius.circular(11.r),
                border: isOtherEnd && !isSelected ? Border.all(color: primaryOrange, width: 1.4) : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryOrange.withValues(alpha: 0.30),
                          blurRadius: 8.r,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: isSelected || isOtherEnd || isToday ? FontWeight.w900 : FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            if (isToday && !isSelected)
              Positioned(
                bottom: 4.h,
                child: Container(
                  width: 4.r,
                  height: 4.r,
                  decoration: const BoxDecoration(color: primaryOrange, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Half a cell of the run's tint.
  Widget _band({required bool show, bool roundLeft = false, bool roundRight = false}) {
    if (!show) return const SizedBox.shrink();
    final round = Radius.circular(10.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.horizontal(
          left: roundLeft ? round : Radius.zero,
          right: roundRight ? round : Radius.zero,
        ),
      ),
    );
  }
}

/// Rounded-square arrow; faded when there is no month that way.
class _MonthButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _MonthButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 20.sp),
      style: IconButton.styleFrom(
        foregroundColor: primaryOrange,
        backgroundColor: primaryOrange.withValues(alpha: 0.10),
        disabledForegroundColor: AppColorsTheme.textMutedColor(context).withValues(alpha: 0.45),
        disabledBackgroundColor: AppColorsTheme.innerCardBg(context),
        fixedSize: Size.square(36.r),
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11.r)),
      ),
    );
  }
}
