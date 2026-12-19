import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// The new batch card: the title field and Start batch, which calls
/// [onStart].
class SupplierNewBatchForm extends StatelessWidget {
  final TextEditingController titleController;
  final VoidCallback onStart;

  const SupplierNewBatchForm({
    super.key,
    required this.titleController,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'supplier_batch_title_field'.tr,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          TextField(
            controller: titleController,
            style: TextStyle(
              fontSize: 12.5.sp,
              color: AppColorsTheme.textMainColor(context),
            ),
            decoration: _inputDecoration(context),
          ),
          UIHelper.verticalSpace(16.h),
          SizedBox(
            height: 48.h,
            child: ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'supplier_batch_start'.tr,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: 'supplier_batch_title_hint'.tr,
      hintStyle: TextStyle(
        fontSize: 12.sp,
        color: AppColorsTheme.textMutedColor(context),
      ),
      filled: true,
      fillColor: AppColorsTheme.background(context),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      enabledBorder: border(AppColorsTheme.borderColor(context)),
      focusedBorder: border(primaryOrange, 1.5),
    );
  }
}
