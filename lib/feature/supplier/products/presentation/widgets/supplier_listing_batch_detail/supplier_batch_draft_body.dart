import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/empty_state_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_batch_model.dart';
import 'supplier_batch_action_button.dart';
import 'supplier_batch_item_card.dart';
import 'supplier_batch_product_count.dart';

/// A draft batch: its product count, title and how batches work, the Add
/// product and Archive batch buttons, and each product with Edit and
/// Remove.
class SupplierBatchDraftBody extends StatelessWidget {
  final SupplierListingBatchModel batch;
  final VoidCallback onAddItem;
  final ValueChanged<SupplierListingBatchItem> onEditItem;
  final ValueChanged<SupplierListingBatchItem> onArchiveItem;
  final VoidCallback onArchiveBatch;

  const SupplierBatchDraftBody({
    super.key,
    required this.batch,
    required this.onAddItem,
    required this.onEditItem,
    required this.onArchiveItem,
    required this.onArchiveBatch,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SupplierBatchProductCount(count: batch.products),
              UIHelper.verticalSpace(12.h),
              Text(
                batch.title,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(8.h),
              Text(
                'Add every product you want reviewed together, then submit them all at once. Nothing is sent to our team until you submit the whole batch.'.tr,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.45,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
              UIHelper.verticalSpace(18.h),
              Wrap(
                spacing: 10.w,
                runSpacing: 8.h,
                children: [
                  SupplierBatchActionButton(
                    icon: Icons.add_rounded,
                    label: 'supplier_batch_item_add_button'.tr,
                    onTap: onAddItem,
                  ),
                  SupplierBatchActionButton(
                    icon: Icons.archive_outlined,
                    label: 'supplier_batch_archive'.tr,
                    outlined: true,
                    onTap: onArchiveBatch,
                  ),
                ],
              ),
              UIHelper.verticalSpace(20.h),
              for (final item in batch.items)
                SupplierBatchItemCard(
                  item: item,
                  onEdit: () => onEditItem(item),
                  onArchive: () => onArchiveItem(item),
                ),
              if (batch.products > 0 && batch.items.isEmpty)
                EmptyStateWidget(
                  icon: Icons.inventory_2_outlined,
                  message: 'supplier_batch_items_unavailable'.tr,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
