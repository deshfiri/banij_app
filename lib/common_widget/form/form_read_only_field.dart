import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../constants/color.dart';
import '../../helpers/ui_helpers.dart';

/// A value that can't be edited, drawn like a form field: muted icon, the
/// value (or "Not set") and, on the right, [badge] or a lock.
class FormReadOnlyField extends StatelessWidget {
  final IconData icon;
  final String? value;
  final Widget? badge;
  final int maxLines;

  const FormReadOnlyField({super.key, required this.icon, required this.value, this.badge, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final text = value?.trim() ?? '';
    final hasValue = text.isNotEmpty;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: muted),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Text(
              hasValue ? text : 'acc_not_set'.tr,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
                color: hasValue ? AppColorsTheme.textMainColor(context) : muted,
              ),
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          badge ?? Icon(Icons.lock_outline_rounded, size: 15.sp, color: muted),
        ],
      ),
    );
  }
}
