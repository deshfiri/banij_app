import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_batch_model.dart';

/// One batch in the list: title, status pill, reference, product count and
/// last update; tapping it calls [onTap].
class SupplierBatchCard extends StatelessWidget {
  final SupplierListingBatchModel batch;
  final VoidCallback onTap;

  const SupplierBatchCard({
    super.key,
    required this.batch,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _batchStatusColor(context, batch);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isDark
                ? darkCardBorderColor
                : primaryOrange.withValues(alpha: 0.22),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 4.w, color: primaryOrange),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          batch.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                      ),
                      UIHelper.horizontalSpace(8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          batch.statusLabel.isEmpty
                              ? batch.status
                              : batch.statusLabel,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  UIHelper.verticalSpace(10.h),
                  Wrap(
                    spacing: 12.w,
                    runSpacing: 8.h,
                    children: [
                      _BatchMeta(
                        icon: Icons.tag_rounded,
                        label: batch.reference.isEmpty ? '—' : batch.reference,
                      ),
                      _BatchMeta(
                        icon: Icons.inventory_2_outlined,
                        label: batch.products == 1
                            ? 'supplier_batches_product_count_one'.tr
                            : 'supplier_batches_products_count'.trParams({
                                'count': batch.products.toString(),
                              }),
                      ),
                      _BatchMeta(
                        icon: Icons.schedule_rounded,
                        label: batch.updatedAt.isEmpty ? '—' : batch.updatedAt,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _batchStatusColor(BuildContext context, SupplierListingBatchModel batch) {
  switch (batch.statusTone.toLowerCase()) {
    case 'success':
      return successGreen;
    case 'info':
      return infoBlue;
    case 'warning':
      return warningYellow;
    case 'danger':
    case 'error':
      return errorRed;
  }
  final status = batch.status.toLowerCase();
  if (status.contains('review') || status == 'submitted') return infoBlue;
  if (status.contains('approved')) return successGreen;
  if (status.contains('reject') || status == 'closed') return errorRed;
  return AppColorsTheme.textMutedColor(context);
}

class _BatchMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BatchMeta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: primaryOrange),
        UIHelper.horizontalSpace(5.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            color: AppColorsTheme.textMutedColor(context),
          ),
        ),
      ],
    );
  }
}
