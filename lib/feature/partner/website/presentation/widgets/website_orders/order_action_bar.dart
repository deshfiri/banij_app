import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Bottom bar of an order: Cancel order and Request return, whichever the
/// API allows, each with its own spinner while it runs.
class OrderActionBar extends StatelessWidget {
  final bool canCancel;
  final bool canReturn;
  final bool cancelling;
  final bool returning;
  final VoidCallback onCancel;
  final VoidCallback onReturn;

  const OrderActionBar({
    super.key,
    required this.canCancel,
    required this.canReturn,
    required this.cancelling,
    required this.returning,
    required this.onCancel,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r));
    Widget spinner(Color color) => SizedBox.square(
      dimension: 18.sp,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        border: Border(top: BorderSide(color: AppColorsTheme.borderColor(context))),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12.r, offset: const Offset(0, -3)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
          child: Row(
            children: [
              if (canCancel)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: cancelling ? null : onCancel,
                    icon: cancelling ? spinner(errorRed) : Icon(Icons.cancel_outlined, size: 18.sp),
                    label: Text(
                      'Cancel order'.tr,
                      style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: errorRed,
                      side: BorderSide(color: errorRed.withValues(alpha: 0.6)),
                      minimumSize: Size(0, 48.h),
                      shape: shape,
                    ),
                  ),
                ),
              if (canCancel && canReturn) UIHelper.horizontalSpace(10.w),
              if (canReturn)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: returning ? null : onReturn,
                    icon: returning ? spinner(Colors.white) : Icon(Icons.assignment_return_outlined, size: 18.sp),
                    label: Text(
                      'Request return'.tr,
                      style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryOrange,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: primaryOrange.withValues(alpha: 0.5),
                      elevation: 0,
                      minimumSize: Size(0, 48.h),
                      shape: shape,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
