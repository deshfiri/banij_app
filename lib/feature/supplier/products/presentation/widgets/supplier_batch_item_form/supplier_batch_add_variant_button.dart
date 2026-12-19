import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';

/// "Add variation" under the variant cards of the batch product form.
class SupplierBatchAddVariantButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SupplierBatchAddVariantButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: Text('supplier_listing_add_variation'.tr),
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryOrange,
        minimumSize: Size.fromHeight(46.h),
        side: BorderSide(color: primaryOrange.withValues(alpha: 0.55)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13.r),
        ),
      ),
    );
  }
}
