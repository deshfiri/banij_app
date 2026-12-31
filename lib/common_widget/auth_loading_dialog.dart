import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../constants/color.dart';
import '../constants/image_const.dart';
import '../helpers/ui_helpers.dart';

class AuthLoadingDialog {
  AuthLoadingDialog._();

  static Future<T> showTask<T>(BuildContext context, Future<T> Function() task) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => const _LoadingDialogView(),
    );
    try {
      final result = await task();
      if (context.mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      return result;
    } catch (e) {
      if (context.mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      rethrow;
    }
  }
}

class _LoadingDialogView extends StatelessWidget {
  const _LoadingDialogView();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppColorsTheme.cardBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        elevation: 16,
        child: Container(
          width: 280.w,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 64.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      strokeWidth: 3.5.w,
                      valueColor: const AlwaysStoppedAnimation<Color>(primaryOrange),
                    ),
                    Image.asset(
                      whiteLogo,
                      width: 26.w,
                      height: 26.w,
                      fit: BoxFit.contain,
                      color: primaryOrange,
                      errorBuilder: (_, _, _) => const Icon(Icons.bolt_rounded, color: primaryOrange, size: 24),
                    ),
                  ],
                ),
              ),
              UIHelper.verticalSpace(22.h),
              Text(
                'please_wait'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(6.h),
              Text(
                'loading_message'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
