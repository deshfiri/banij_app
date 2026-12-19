import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// A labelled text field of the batch product form; [requiredField] adds
/// " *" to the label and [readOnly] shows a calendar icon.
class SupplierBatchFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool requiredField;
  final bool readOnly;
  final VoidCallback? onTap;

  const SupplierBatchFormField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.maxLines = 1,
    this.keyboardType,
    this.requiredField = false,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            requiredField ? '$label *' : label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(5.h),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColorsTheme.textMainColor(context),
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 11.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
              suffixIcon: readOnly
                  ? Icon(
                      Icons.calendar_month_outlined,
                      size: 18.sp,
                      color: primaryOrange,
                    )
                  : null,
              filled: true,
              fillColor: AppColorsTheme.background(context),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 11.w,
                vertical: 12.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11.r),
                borderSide: BorderSide(
                  color: AppColorsTheme.borderColor(context),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11.r),
                borderSide: const BorderSide(color: primaryOrange, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
