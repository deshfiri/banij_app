import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_batch_model.dart';
import 'supplier_batch_item_card.dart';
import 'supplier_batch_product_count.dart';

/// A submitted batch: its product count and products, read-only.
class SupplierBatchReviewBody extends StatelessWidget {
  final SupplierListingBatchModel batch;

  const SupplierBatchReviewBody({super.key, required this.batch});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
      children: [
        SupplierBatchProductCount(count: batch.products),
        UIHelper.verticalSpace(12.h),
        for (final item in batch.items) SupplierBatchItemCard(item: item),
      ],
    );
  }
}
