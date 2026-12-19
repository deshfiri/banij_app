import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// A red "nothing here yet" note inside a dashboard card ("No payment
/// history yet"), shown in place of figures the account doesn't have.
class DashboardEmptyNotice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;

  const DashboardEmptyNotice({super.key, required this.icon, required this.title, this.body});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final body = this.body;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: errorRed.withValues(alpha: isDark ? 0.14 : 0.07),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: errorRed.withValues(alpha: isDark ? 0.4 : 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: errorRed.withValues(alpha: isDark ? 0.22 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18.sp, color: errorRed),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: errorRed),
                ),
                if (body != null) ...[
                  UIHelper.verticalSpace(2.h),
                  Text(
                    body,
                    style: TextStyle(fontSize: 11.5.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
