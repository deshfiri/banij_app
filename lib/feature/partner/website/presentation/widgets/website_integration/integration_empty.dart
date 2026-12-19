import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Centred empty state, as on the website: icon, title, one line.
class IntegrationEmpty extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String text;

  const IntegrationEmpty({super.key, required this.icon, required this.title, required this.text, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
        children: [
          Container(
            width: 46.w,
            height: 46.w,
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Icon(icon, size: 20.sp, color: iconColor ?? muted),
          ),
          UIHelper.verticalSpace(10.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(3.h),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, height: 1.35, color: muted),
          ),
        ],
      ),
    );
  }
}
