import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// "3 products" chip at the top of a batch.
class SupplierBatchProductCount extends StatelessWidget {
  final int count;

  const SupplierBatchProductCount({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final label = count == 1
        ? 'supplier_batches_product_count_one'.tr
        : 'supplier_batches_products_count'.trParams({
            'count': count.toString(),
          });
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 15.sp, color: primaryOrange),
          UIHelper.horizontalSpace(6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              color: primaryOrange,
            ),
          ),
        ],
      ),
    );
  }
}
