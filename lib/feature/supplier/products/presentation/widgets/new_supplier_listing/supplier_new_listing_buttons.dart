import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// "Add variation" and "Save draft" under the new listing form; Save draft
/// is disabled, with a spinner, while [isSaving].
class SupplierNewListingButtons extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onAddVariation;
  final VoidCallback onSave;

  const SupplierNewListingButtons({
    super.key,
    required this.isSaving,
    required this.onAddVariation,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onAddVariation,
            icon: const Icon(Icons.add_rounded),
            label: Text('supplier_listing_add_variation'.tr),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryOrange,
              minimumSize: Size.fromHeight(48.h),
              side: BorderSide(color: primaryOrange.withValues(alpha: 0.55)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ),
        UIHelper.horizontalSpace(10.w),
        Expanded(
          child: ElevatedButton(
            onPressed: isSaving ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              minimumSize: Size.fromHeight(48.h),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: isSaving
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'supplier_listing_save_draft'.tr,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
