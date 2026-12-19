import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// Shared input decoration: filled, rounded, orange border on focus.
InputDecoration addressFieldDecoration(BuildContext context, {required String hint, IconData? icon}) {
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
    filled: true,
    fillColor: AppColorsTheme.background(context),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
    prefixIcon: icon == null ? null : Icon(icon, size: 18.sp, color: primaryOrange),
    prefixIconConstraints: BoxConstraints(minWidth: 40.w),
    enabledBorder: border(AppColorsTheme.borderColor(context)),
    focusedBorder: border(primaryOrange, 1.5),
    border: border(AppColorsTheme.borderColor(context)),
  );
}
