import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_offer_model.dart';

/// The orange card at the top of an offer: photo, product, variant and
/// status, the supplier rate and, when preferred, the preferred badge.
class SupplierOfferPriceCard extends StatelessWidget {
  final SupplierOfferModel offer;

  const SupplierOfferPriceCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final statusColor = _offerStatusColor(context, offer.status);
    final image = offer.image;
    return Container(
      padding: EdgeInsets.all(17.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.homeHeroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.15),
            blurRadius: 14.r,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: image.isEmpty
                    ? _offerImagePlaceholder()
                    : Image.network(
                        image,
                        width: 66.w,
                        height: 66.w,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _offerImagePlaceholder(),
                      ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (offer.variantLabel.isNotEmpty) ...[
                      UIHelper.verticalSpace(5.h),
                      Text(
                        offer.variantLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.white.withValues(alpha: 0.8),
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
          UIHelper.verticalSpace(18.h),
          Text(
            'supplier_offer_supplier_rate'.tr,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          UIHelper.verticalSpace(3.h),
          Text(
            offer.supplierRate?.display ?? '—',
            style: TextStyle(
              fontSize: 27.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          if (offer.isPreferred) ...[
            UIHelper.verticalSpace(10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 13.sp, color: Colors.white),
                  UIHelper.horizontalSpace(4.w),
                  Text(
                    'supplier_my_products_preferred'.tr,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _offerImagePlaceholder() => Container(
    width: 66.w,
    height: 66.w,
    color: Colors.white.withValues(alpha: 0.15),
    child: Icon(Icons.inventory_2_outlined, size: 28.sp, color: Colors.white),
  );
}

/// The offer's status on a white pill, its text tinted with [color].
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
        color: Colors.white,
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
