import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../model/dashboard_spend_summary.dart';

/// Where the money went: one bar split by purpose, then a row per purpose
/// with its amount and share. Purposes come largest first.
class DashboardSpendBreakdown extends StatelessWidget {
  final DashboardSpendSummary summary;

  const DashboardSpendBreakdown({super.key, required this.summary});

  static const _palette = [primaryOrange, infoBlue, successGreen, purpleAccent];

  /// Colour of the purpose at [index]; the rest share a neutral grey.
  static Color colorAt(int index) => index < _palette.length ? _palette[index] : textMuted;

  @override
  Widget build(BuildContext context) {
    final slices = summary.slices;
    if (slices.isEmpty) {
      return Text(
        'No expense breakdown yet'.tr,
        style: TextStyle(fontSize: 12.sp, color: AppColorsTheme.textMutedColor(context)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: SizedBox(
            height: 10.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < slices.length; i++) ...[
                  if (i > 0) SizedBox(width: 2.w),
                  Expanded(
                    flex: (summary.shareOf(slices[i]) * 1000).round().clamp(1, 1000),
                    child: ColoredBox(color: colorAt(i)),
                  ),
                ],
              ],
            ),
          ),
        ),
        UIHelper.verticalSpace(10.h),
        for (var i = 0; i < slices.length; i++)
          _SliceRow(slice: slices[i], color: colorAt(i), share: summary.shareOf(slices[i])),
      ],
    );
  }
}

class _SliceRow extends StatelessWidget {
  final DashboardSpendItem slice;
  final Color color;
  final double share;

  const _SliceRow({required this.slice, required this.color, required this.share});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3.r)),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Text(
              slice.label.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Text(
            slice.formatted,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Container(
            width: 42.w,
            padding: EdgeInsets.symmetric(vertical: 2.h),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.2 : 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              '${(share * 100).round()}%',
              style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
