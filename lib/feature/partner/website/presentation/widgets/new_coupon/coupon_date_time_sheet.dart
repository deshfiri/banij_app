import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/coupon_date_time_controller.dart';
import 'coupon_calendar.dart';
import 'coupon_time_picker.dart';
import 'new_coupon_bar.dart' show CouponSheetButtons;

/// Bottom sheet to choose when a coupon starts or ends: the choice on a
/// brand panel, the calendar, the time, then Cancel and Done.
class CouponDateTimeSheet extends StatelessWidget {
  final String title;

  /// The coupon's other date, marked on the calendar.
  final DateTime otherEnd;

  /// Shown when the chosen time is before the earliest one.
  final String? tooEarlyMessage;

  const CouponDateTimeSheet({super.key, required this.title, required this.otherEnd, this.tooEarlyMessage});

  /// The chosen date and time, or null when cancelled.
  static Future<DateTime?> show(
    BuildContext context, {
    required String title,
    required DateTime initial,
    required DateTime earliest,
    required DateTime otherEnd,
    String? tooEarlyMessage,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColorsTheme.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (_) => ChangeNotifierProvider(
        create: (_) => CouponDateTimeController(initial: initial, earliest: earliest),
        child: CouponDateTimeSheet(title: title, otherEnd: otherEnd, tooEarlyMessage: tooEarlyMessage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CouponDateTimeController>();

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 14.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColorsTheme.borderColor(context),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            _ChoicePanel(title: title, value: c.value),
            UIHelper.verticalSpace(14.h),
            CouponCalendar(controller: c, otherEnd: otherEnd),
            Divider(height: 14.h, color: AppColorsTheme.borderColor(context)),
            CouponTimePicker(controller: c),
            if (!c.isValid && tooEarlyMessage != null)
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Text(
                  tooEarlyMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.redAccent),
                ),
              ),
            UIHelper.verticalSpace(12.h),
            CouponSheetButtons(
              confirmLabel: 'Done'.tr,
              onCancel: () => Navigator.pop(context),
              onConfirm: c.isValid ? () => Navigator.pop(context, c.value) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// What is chosen so far, on the app's brand gradient.
class _ChoicePanel extends StatelessWidget {
  final String title;
  final DateTime value;

  const _ChoicePanel({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColorsTheme.homeHeroGradient(context),
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.calendar_month_rounded, size: 20.sp, color: Colors.white),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11.5.sp, color: Colors.white.withValues(alpha: 0.85)),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat('EEE, d MMM yyyy').format(value),
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Text(
            DateFormat('h:mm a').format(value),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
