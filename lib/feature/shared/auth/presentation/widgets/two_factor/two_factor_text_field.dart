import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// Bold label above a 2FA field.
class TwoFactorFieldLabel extends StatelessWidget {
  final String text;

  const TwoFactorFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context)),
      ),
    );
  }
}

/// Filled, rounded text field with the orange focus border used on the 2FA
/// screen. [isCode] gives the large spaced-out digits style for the 6-digit
/// code.
class TwoFactorTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool isCode;

  const TwoFactorTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.maxLength,
    this.isCode = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      textAlign: isCode ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontSize: isCode ? 20.sp : 13.5.sp,
        fontWeight: isCode ? FontWeight.w900 : FontWeight.w500,
        letterSpacing: isCode ? 8 : 0,
        color: AppColorsTheme.textMainColor(context),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        counterText: '',
        hintStyle: TextStyle(
          fontSize: isCode ? 18.sp : 13.sp,
          letterSpacing: isCode ? 8 : 0,
          color: AppColorsTheme.textMutedColor(context),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        filled: true,
        fillColor: isDark ? AppColorsTheme.innerCardBg(context) : lightBackground,
        border: border(AppColorsTheme.borderColor(context)),
        enabledBorder: border(isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.2)),
        focusedBorder: border(primaryOrange, 1.5.w),
      ),
    );
  }
}
