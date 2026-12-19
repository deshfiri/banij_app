import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_model.dart';
import '../../../../core/presentation/widgets/supplier_media_headers.dart';
import 'supplier_listing_card_decoration.dart';
import 'supplier_listing_variant_placeholder.dart';
import 'supplier_listing_variant_tile.dart';

/// A listing request under review, read-only: its variations in
/// [statusColor], a "cannot be changed" note, its review history and its
/// photo (loaded with the supplier's token).
class SupplierListingReviewBody extends StatelessWidget {
  final SupplierListingModel listing;
  final Color statusColor;

  const SupplierListingReviewBody({
    super.key,
    required this.listing,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: supplierListingDetailCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'supplier_listing_variations'.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              if (listing.items.isEmpty)
                const SupplierListingVariantPlaceholder()
              else
                for (final variant in listing.items)
                  _ReviewVariantTile(
                    variant: variant,
                    statusColor: statusColor,
                  ),
            ],
          ),
        ),
        UIHelper.verticalSpace(12.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: AppColorsTheme.cardBg(context),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  'This request is being reviewed and cannot be changed.'.tr,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (listing.history.isNotEmpty) ...[
          UIHelper.verticalSpace(16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: supplierListingDetailCardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Review history'.tr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(10.h),
                for (final history in listing.history) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          history.newStatus,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                      ),
                      Text(
                        _formatHistoryDate(history.changedAt),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ],
                  ),
                  if (history.reason.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 3.h, bottom: 8.h),
                      child: Text(
                        history.reason,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
        if (listing.primaryImageUrl != null &&
            listing.primaryImageUrl!.isNotEmpty) ...[
          UIHelper.verticalSpace(16.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: CachedNetworkImage(
              imageUrl: listing.primaryImageUrl!,
              width: double.infinity,
              height: 180.h,
              fit: BoxFit.cover,
              httpHeaders: supplierMediaHeaders(),
              errorWidget: (_, _, _) => Container(
                height: 180.h,
                color: AppColorsTheme.innerCardBg(context),
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A variation of a request under review, in the request's status colour.
class _ReviewVariantTile extends StatelessWidget {
  final SupplierListingVariantModel variant;
  final Color statusColor;

  const _ReviewVariantTile({required this.variant, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    return SupplierListingVariantTile(
      variant: variant,
      statusColor: statusColor,
    );
  }
}

/// [raw] as "m/d/yyyy, hh:mm", or as given when it is not a date.
String _formatHistoryDate(String raw) {
  final date = DateTime.tryParse(raw);
  if (date == null) return raw;
  return '${date.month}/${date.day}/${date.year}, '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
