import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../partner_ui.dart';

/// The coupon's time left as a small pill ("⏱ 2d 14:35:12"), red on its last
/// day. A quiet "Starts 20 Dec 2026" before [startsAt], and "Ended …" once
/// [expiresAt] passes.
class CouponCountdown extends StatelessWidget {
  final DateTime startsAt;
  final DateTime expiresAt;

  /// The current time, ticking every second.
  final ValueListenable<DateTime> clock;

  const CouponCountdown({super.key, required this.startsAt, required this.expiresAt, required this.clock});

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static String _timeLeft(Duration left) => [
        if (left.inDays > 0) '@countd'.trParams({'count': '${left.inDays}'}),
        '${_twoDigits(left.inHours % 24)}:${_twoDigits(left.inMinutes % 60)}:${_twoDigits(left.inSeconds % 60)}',
      ].join(' ');

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: clock,
      builder: (context, now, _) {
        final left = expiresAt.difference(now);
        final isOver = left <= Duration.zero;
        final isWaiting = !isOver && startsAt.isAfter(now);
        final color = isOver || isWaiting
            ? AppColorsTheme.textMutedColor(context)
            : left.inDays == 0
                ? errorRed
                : primaryOrange;

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isOver
                    ? Icons.timer_off_outlined
                    : isWaiting
                        ? Icons.event_outlined
                        : Icons.timer_outlined,
                size: 12.sp,
                color: color,
              ),
              UIHelper.horizontalSpace(4.w),
              Flexible(
                child: Text(
                  isOver
                      ? '${'Ended'.tr} ${PartnerUi.date(expiresAt)}'
                      : isWaiting
                          ? '${'Starts'.tr} ${PartnerUi.date(startsAt)}'
                          : _timeLeft(left),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
