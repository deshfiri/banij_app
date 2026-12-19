import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_batch_model.dart';
import '../../../../core/presentation/widgets/supplier_media_headers.dart';

/// One product in a batch: its name, reference and status, each variant's
/// rate, quantity and supply mode, and its photo. [onEdit] and [onArchive]
/// add the Edit and Remove buttons (a draft only).
class SupplierBatchItemCard extends StatelessWidget {
  final SupplierListingBatchItem item;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  const SupplierBatchItemCard({
    super.key,
    required this.item,
    this.onEdit,
    this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? darkCardBorderColor
              : primaryOrange.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BatchItemHeader(item: item),
          if (onEdit != null || onArchive != null) ...[
            UIHelper.verticalSpace(8.h),
            _BatchItemActions(onEdit: onEdit, onArchive: onArchive),
          ],
          UIHelper.verticalSpace(10.h),
          for (final variant in item.variants)
            _BatchVariantInfo(variant: variant, itemName: item.name),
          UIHelper.verticalSpace(8.h),
          _BatchItemImage(imageUrl: item.imageUrl),
        ],
      ),
    );
  }
}

/// Name and reference, with the status pill on the right.
class _BatchItemHeader extends StatelessWidget {
  final SupplierListingBatchItem item;

  const _BatchItemHeader({required this.item});

  @override
  Widget build(BuildContext context) {
    final itemStatus = item.status.toLowerCase();
    final statusColor = itemStatus.contains('review')
        ? infoBlue
        : itemStatus.contains('approved')
        ? successGreen
        : itemStatus.contains('draft')
        ? AppColorsTheme.textMutedColor(context)
        : warningYellow;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              if (item.reference.isNotEmpty)
                Text(
                  item.reference,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
            ],
          ),
        ),
        _BatchItemStatus(label: item.statusLabel, color: statusColor),
      ],
    );
  }
}

class _BatchItemStatus extends StatelessWidget {
  final String label;
  final Color color;

  const _BatchItemStatus({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final status = label.isEmpty
        ? 'supplier_batch_item_status_pending'.tr
        : label;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// Edit and Remove, each shown when its callback is given.
class _BatchItemActions extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  const _BatchItemActions({this.onEdit, this.onArchive});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4.w,
      children: [
        if (onEdit != null)
          TextButton.icon(
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, size: 15.sp),
            label: Text('supplier_batch_item_edit'.tr),
            style: TextButton.styleFrom(
              foregroundColor: primaryOrange,
              visualDensity: VisualDensity.compact,
            ),
          ),
        if (onArchive != null)
          TextButton.icon(
            onPressed: onArchive,
            icon: Icon(Icons.archive_outlined, size: 15.sp),
            label: Text('supplier_batch_item_remove'.tr),
            style: TextButton.styleFrom(
              foregroundColor: errorRed,
              visualDensity: VisualDensity.compact,
            ),
          ),
      ],
    );
  }
}

/// One variant: its label (the product name when it has none), rate and
/// quantity, and supply mode.
class _BatchVariantInfo extends StatelessWidget {
  final SupplierListingBatchVariant variant;
  final String itemName;

  const _BatchVariantInfo({required this.variant, required this.itemName});

  @override
  Widget build(BuildContext context) {
    final rate = variant.rateDisplay.isEmpty
        ? (variant.rate.isEmpty ? '—' : variant.rate)
        : variant.rateDisplay;
    final quantity = variant.quantity.isEmpty ? '—' : variant.quantity;
    final supplyMode = variant.supplyMode == 'on_demand'
        ? 'supplier_batch_on_demand'.tr
        : 'supplier_batch_ready_stock'.tr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          variant.label.isEmpty ? itemName : variant.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
        UIHelper.verticalSpace(3.h),
        Text(
          '${'supplier_listing_rate'.tr}: $rate  •  '
          '${'supplier_listing_quantity'.tr}: $quantity',
          style: TextStyle(
            fontSize: 11.5.sp,
            color: AppColorsTheme.textMutedColor(context),
          ),
        ),
        UIHelper.verticalSpace(3.h),
        Text(
          '${'supplier_batch_supply_mode'.tr}: $supplyMode',
          style: TextStyle(
            fontSize: 10.5.sp,
            fontWeight: FontWeight.w600,
            color: AppColorsTheme.textMutedColor(context),
          ),
        ),
        UIHelper.verticalSpace(6.h),
      ],
    );
  }
}

/// The product photo (loaded with the supplier's token), or a "No image"
/// tile.
class _BatchItemImage extends StatelessWidget {
  final String? imageUrl;

  const _BatchItemImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: url != null && url.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: url,
              width: 140.w,
              height: 100.h,
              fit: BoxFit.cover,
              httpHeaders: supplierMediaHeaders(),
              placeholder: (_, _) => Container(
                width: 140.w,
                height: 100.h,
                color: AppColorsTheme.innerCardBg(context),
                child: Center(
                  child: SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryOrange,
                    ),
                  ),
                ),
              ),
              errorWidget: (_, _, _) => Container(
                width: 140.w,
                height: 100.h,
                color: AppColorsTheme.innerCardBg(context),
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            )
          : Container(
              width: 140.w,
              height: 86.h,
              color: AppColorsTheme.innerCardBg(context),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 24.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                  UIHelper.verticalSpace(4.h),
                  Text(
                    'supplier_batch_item_no_image'.tr,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
