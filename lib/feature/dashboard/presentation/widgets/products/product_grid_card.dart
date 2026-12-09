import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/all_routes.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../product_detail_screen.dart';
import '../dashboard_card_decoration.dart';
import 'product_card_data.dart';

/// Professional grid card: image, featured badge, title, category,
/// price, MOQ pill, and interactive gradient "View details" button with press animation.
class ProductGridCard extends StatefulWidget {
  final ProductCardData product;
  final bool isOwned;

  const ProductGridCard({super.key, required this.product, this.isOwned = false});

  /// Height the grid should give each card.
  static double get extent => 275.h;

  @override
  State<ProductGridCard> createState() => _ProductGridCardState();
}

class _ProductGridCardState extends State<ProductGridCard> {
  bool _isPressed = false;

  void _openDetail(BuildContext context) {
    Navigator.pushNamed(
      context,
      Routes.productDetailScreen,
      arguments: ProductDetailArgs(widget.product.model, isOwned: widget.isOwned),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = 18.r;
    final product = widget.product;
    final isOwned = widget.isOwned;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () => _openDetail(context),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Container(
          decoration: DashboardCardDecoration.of(context, radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProductImage(product: product, radius: radius),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(10.w, 4.h, 10.w, 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                      if (product.category.isNotEmpty) ...[
                        UIHelper.verticalSpace(2.h),
                        Text(
                          product.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10.5.sp, color: AppColorsTheme.textMutedColor(context)),
                        ),
                      ],
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.priceText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                            decoration: BoxDecoration(
                              color: primaryOrange.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              isOwned
                                  ? 'Owned: @qty'.trParams({'qty': '${product.model.ownedUnits ?? '—'}'})
                                  : 'Min: @qty'.trParams({'qty': '${product.minQty}'}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColorsTheme.textMutedColor(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(8.h),
                      _ViewDetailsButton(onTap: () => _openDetail(context)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final ProductCardData product;
  final double radius;

  const _ProductImage({required this.product, required this.radius});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = Center(
      child: Icon(Icons.shopping_bag_outlined, color: primaryOrange, size: 32.sp),
    );
    final url = product.imageUrl;

    return Padding(
      padding: EdgeInsets.fromLTRB(10.w, 10.w, 10.w, 4.w),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: primaryOrange.withValues(alpha: 0.4),
            width: 1.5.w,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: 0.12),
              blurRadius: 6.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                height: 112.h,
                width: double.infinity,
                color: primaryOrange.withValues(alpha: isDark ? 0.12 : 0.06),
                child: url == null || url.isEmpty
                    ? placeholder
                    : CachedNetworkImage(imageUrl: url, fit: BoxFit.cover, errorWidget: (_, _, _) => placeholder),
              ),
            ),
            if (product.isFeatured)
              Positioned(
                top: 6.h,
                left: 6.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.5.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                    borderRadius: BorderRadius.circular(6.r),
                    boxShadow: [
                      BoxShadow(
                        color: primaryOrange.withValues(alpha: 0.3),
                        blurRadius: 4.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 9.sp, color: Colors.white),
                      UIHelper.horizontalSpace(2.w),
                      Text(
                        'FEATURED'.tr,
                        style: TextStyle(fontSize: 7.5.sp, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Primary orange gradient "View details" button opening product details.
class _ViewDetailsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewDetailsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(color: primaryOrange.withValues(alpha: 0.35), blurRadius: 8.r, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.visibility_outlined,
            color: Colors.white,
            size: 15.sp,
          ),
          UIHelper.horizontalSpace(5.w),
          Text(
            'View details'.tr,
            style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
