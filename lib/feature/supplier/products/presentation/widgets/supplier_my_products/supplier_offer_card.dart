import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_offer_model.dart';

/// One offer in My products: photo, name, reference, BPC and status, the
/// preferred badge, variant, units in stock, supply mode and rate. [onTap]
/// opens the offer.
class SupplierOfferCard extends StatelessWidget {
  final SupplierOfferModel offer;
  final VoidCallback onTap;

  const SupplierOfferCard({
    super.key,
    required this.offer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _offerStatusColor(context, offer.status);
    final hasStock = offer.availableQuantity > 0;

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: offer.isPreferred
                  ? primaryOrange.withValues(alpha: 0.48)
                  : AppColorsTheme.borderColor(context),
            ),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withValues(alpha: 0.045),
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OfferImage(imageUrl: offer.image),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.productName.isEmpty
                              ? 'supplier_my_products_product'.tr
                              : offer.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                        UIHelper.verticalSpace(5.h),
                        Text(
                          offer.reference,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorsTheme.textMutedColor(context),
                          ),
                        ),
                        if (offer.bpc.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          Text(
                            '${'supplier_offer_bpc'.tr}: ${offer.bpc}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColorsTheme.textMutedColor(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(7.w),
                  _OfferStatusBadge(
                    label: offer.statusLabel.isEmpty
                        ? offer.status
                        : offer.statusLabel,
                    color: statusColor,
                  ),
                ],
              ),
              if (offer.isPreferred) ...[
                UIHelper.verticalSpace(10.h),
                _PreferredBadge(),
              ],
              UIHelper.verticalSpace(12.h),
              Divider(height: 1, color: AppColorsTheme.borderColor(context)),
              UIHelper.verticalSpace(11.h),
              Row(
                children: [
                  Expanded(
                    child: _OfferMeta(
                      icon: Icons.sell_outlined,
                      label: offer.variantLabel.isEmpty
                          ? offer.variantSku
                          : offer.variantLabel,
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  _OfferMeta(
                    icon: Icons.inventory_2_outlined,
                    label: '${offer.availableQuantity}',
                    tone: hasStock ? successGreen : warningYellow,
                  ),
                ],
              ),
              UIHelper.verticalSpace(10.h),
              Row(
                children: [
                  Expanded(
                    child: _OfferMeta(
                      icon: Icons.local_shipping_outlined,
                      label: offer.supplyModeLabel,
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Text(
                    offer.supplierRate?.display ?? '—',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: primaryOrange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The product photo, or a box icon when there is none or it fails.
class _OfferImage extends StatelessWidget {
  final String imageUrl;

  const _OfferImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 58.w,
        height: 58.w,
        color: primaryOrange.withValues(alpha: 0.1),
        child: imageUrl.isEmpty
            ? Icon(
                Icons.inventory_2_outlined,
                size: 26.sp,
                color: primaryOrange,
              )
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => Icon(
                  Icons.inventory_2_outlined,
                  size: 26.sp,
                  color: primaryOrange,
                ),
                errorWidget: (_, _, _) => Icon(
                  Icons.inventory_2_outlined,
                  size: 26.sp,
                  color: primaryOrange,
                ),
              ),
      ),
    );
  }
}

/// An icon with a one-line label ("—" when empty), muted unless [tone].
class _OfferMeta extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? tone;

  const _OfferMeta({required this.icon, required this.label, this.tone});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14.sp,
          color: tone ?? AppColorsTheme.textMutedColor(context),
        ),
        UIHelper.horizontalSpace(5.w),
        Flexible(
          child: Text(
            label.isEmpty ? '—' : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: tone ?? AppColorsTheme.textMutedColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// The offer's status pill, tinted with [color].
class _OfferStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _OfferStatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 100.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// The "Preferred" pill with a star.
class _PreferredBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 12.sp, color: primaryOrange),
          UIHelper.horizontalSpace(4.w),
          Text(
            'supplier_my_products_preferred'.tr,
            style: TextStyle(
              fontSize: 9.sp,
              fontWeight: FontWeight.w800,
              color: primaryOrange,
            ),
          ),
        ],
      ),
    );
  }
}

Color _offerStatusColor(BuildContext context, String status) {
  switch (status.toLowerCase()) {
    case 'active':
      return successGreen;
    case 'pending':
    case 'under_review':
      return warningYellow;
    case 'rejected':
    case 'inactive':
      return errorRed;
    default:
      return AppColorsTheme.textMutedColor(context);
  }
}
