import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// A labelled picker of the batch product form: None, then [options] as
/// (value, label) pairs; a [value] not among them is still offered.
class SupplierBatchFormDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<(String, String)> options;
  final ValueChanged<String?> onChanged;

  const SupplierBatchFormDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final knownValues = options.map((option) => option.$1).toSet();
    final currentValue = value;
    final safeValue = knownValues.contains(currentValue)
        ? currentValue
        : currentValue != null && currentValue.isNotEmpty
        ? currentValue
        : '';
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(5.h),
          DropdownButtonFormField<String>(
            initialValue: safeValue,
            items: [
              DropdownMenuItem(value: '', child: Text('None'.tr)),
              if (currentValue != null &&
                  currentValue.isNotEmpty &&
                  !knownValues.contains(currentValue))
                DropdownMenuItem(
                  value: currentValue,
                  child: Text(currentValue),
                ),
              for (final option in options)
                DropdownMenuItem(
                  value: option.$1,
                  child: Text(
                    option.$2.isEmpty ? option.$1 : option.$2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColorsTheme.background(context),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10.w,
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
