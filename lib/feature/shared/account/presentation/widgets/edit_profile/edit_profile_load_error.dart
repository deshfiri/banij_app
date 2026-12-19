import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// The details to edit could not be loaded: the reason and "Try again".
class EditProfileLoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const EditProfileLoadError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 46.sp, color: AppColorsTheme.textMutedColor(context)),
            UIHelper.verticalSpace(12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5.sp, color: AppColorsTheme.textMutedColor(context)),
            ),
            UIHelper.verticalSpace(16.h),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: const Text('Try again', style: TextStyle(fontWeight: FontWeight.w800)),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryOrange,
                side: const BorderSide(color: primaryOrange),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
