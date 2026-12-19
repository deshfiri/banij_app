import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';

/// The batch product form's button pinned at the bottom: Add product, or
/// Save changes when [isEditing]; a spinner and disabled while [isSaving].
class SupplierBatchItemSaveBar extends StatelessWidget {
  final bool isEditing;
  final bool isSaving;
  final VoidCallback onSave;

  const SupplierBatchItemSaveBar({
    super.key,
    required this.isEditing,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
        child: SizedBox(
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed: isSaving ? null : onSave,
            icon: isSaving
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    isEditing ? Icons.save_outlined : Icons.add_rounded,
                    size: 18.sp,
                  ),
            label: Text(
              isEditing
                  ? 'supplier_batch_item_save_changes'.tr
                  : 'supplier_batch_item_add_button'.tr,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              disabledBackgroundColor: primaryOrange.withValues(alpha: 0.5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13.r),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
