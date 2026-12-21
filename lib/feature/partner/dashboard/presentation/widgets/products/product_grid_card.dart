import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/all_routes.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../product_detail_screen.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import 'product_card_data.dart';

/// Product grid card, in the cart's style: a raised card with a coloured strip
/// down its left side, the product photo framed in the strip's colour with
/// featured and variant chips, then category, name, price, quantity and stock,
/// and a "View details" action. The whole card opens the product detail screen.
class ProductGridCard extends StatelessWidget {
  final ProductCardData product;
  final bool isOwned;

  /// Colour of the strip down the card's left side and of the photo frame.
  final Color accentColor;

  const ProductGridCard({
    super.key,
    required this.product,
    this.isOwned = false,
    this.accentColor = primaryOrange,
  });

  /// Strip colour for the card at [index]: orange, teal, light orange, repeating.
  static Color accentAt(int index) {
    const order = [0, 2, 1];
    return AccentStripCard.accents[order[index % order.length]];
  }

  /// Height the grid should give each card.
  static double get extent => 284.h;

  /// Inset of the photo frame from the card's edges.
  static double get imageInset => 7.w;

  /// Height of the photo frame at the top of the card.
  static double get imageHeight => 122.h;

  void _openDetail(BuildContext context) {
    Navigator.pushNamed(
      context,
      Routes.productDetailScreen,
      arguments: ProductDetailArgs(product.model, isOwned: isOwned),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AccentStripCard(
      accentColor: accentColor,
      radius: DashboardCardDecoration.homeRadius,
      padding: EdgeInsets.zero,
      onTap: () => _openDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductImage(product: product, accentColor: accentColor),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.category.isNotEmpty) ...[
                    Text(
                      product.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                  ],
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    product.priceText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: primaryOrange,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  UIHelper.verticalSpace(3.h),
                  _MetaRow(product: product, isOwned: isOwned),
                  UIHelper.verticalSpace(8.h),
                  const _ViewDetailsButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Product photo in a rounded frame with a soft border in the card's accent
/// colour, or a placeholder, with the featured and variant chips on top.
class _ProductImage extends StatelessWidget {
  final ProductCardData product;
  final Color accentColor;

  const _ProductImage({required this.product, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final url = product.imageUrl;
    final variants = product.model.variantCount ?? 0;
    final frameRadius = (DashboardCardDecoration.homeRadius - 3).r;
    final placeholder = Center(
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: isDark ? accentColor.withValues(alpha: 0.14) : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: accentColor.withValues(alpha: isDark ? 0.25 : 0.18)),
        ),
        child: Icon(Icons.shopping_bag_outlined, color: accentColor, size: 20.sp),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(ProductGridCard.imageInset, ProductGridCard.imageInset, ProductGridCard.imageInset, 0),
      child: Container(
        height: ProductGridCard.imageHeight,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Color.alphaBlend(accentColor.withValues(alpha: 0.07), Colors.white),
          borderRadius: BorderRadius.circular(frameRadius),
          border: Border.all(color: accentColor.withValues(alpha: isDark ? 0.32 : 0.30), width: 1.w),
        ),
        child: ClipRRect(
          // Just inside the border, so the photo meets it cleanly.
          borderRadius: BorderRadius.circular(frameRadius - 1.w),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url == null || url.isEmpty)
                placeholder
              else
                CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => placeholder,
                  errorWidget: (_, _, _) => placeholder,
                ),
              if (product.isFeatured)
                Positioned(
                  top: 6.h,
                  left: 6.w,
                  child: _ImageChip(
                    icon: Icons.star_rounded,
                    label: 'Featured'.tr,
                    gradient: const LinearGradient(colors: [heroHomeStart, heroHomeEnd]),
                  ),
                ),
              if (variants > 1)
                Positioned(
                  bottom: 6.h,
                  left: 6.w,
                  child: _ImageChip(
                    icon: Icons.layers_outlined,
                    label: '$variants ${'variants'.tr}',
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small white-on-colour label shown over the product image.
class _ImageChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final Gradient? gradient;

  const _ImageChip({required this.icon, required this.label, this.color, this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(color: color, gradient: gradient, borderRadius: BorderRadius.circular(6.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.sp, color: Colors.white),
          UIHelper.horizontalSpace(3.w),
          Text(
            label,
            style: TextStyle(fontSize: 9.sp, height: 1.2, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// "Min: 5" (or "Owned: 20") on the left, stock status on the right.
class _MetaRow extends StatelessWidget {
  final ProductCardData product;
  final bool isOwned;

  const _MetaRow({required this.product, required this.isOwned});

  @override
  Widget build(BuildContext context) {
    final stock = int.tryParse(product.model.wholesale?.inStock?.trim() ?? '');
    final quantity = isOwned
        ? 'Owned: @qty'.trParams({'qty': '${product.model.ownedUnits ?? '—'}'})
        : 'Min: @qty'.trParams({'qty': '${product.minQty}'});
    final style = TextStyle(fontSize: 10.sp, height: 1.3, fontWeight: FontWeight.w500);

    return Row(
      children: [
        Expanded(
          child: Text(
            quantity,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: AppColorsTheme.textMutedColor(context)),
          ),
        ),
        if (stock != null) ...[
          UIHelper.horizontalSpace(6.w),
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(color: stock > 0 ? successGreen : errorRed, shape: BoxShape.circle),
          ),
          UIHelper.horizontalSpace(4.w),
          // The quantity gives way first; the stock label stays whole.
          Text(
            (stock > 0 ? 'products_in_stock' : 'products_out_of_stock').tr,
            maxLines: 1,
            style: style.copyWith(color: stock > 0 ? successGreen : errorRed),
          ),
        ],
      ],
    );
  }
}

/// Outlined orange "View details →" bar; the card itself handles the tap.
class _ViewDetailsButton extends StatelessWidget {
  const _ViewDetailsButton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 32.h,
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: isDark ? 0.14 : 0.07),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: primaryOrange.withValues(alpha: isDark ? 0.45 : 0.35), width: 1.w),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              'View details'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: primaryOrange),
            ),
          ),
          UIHelper.horizontalSpace(4.w),
          Icon(Icons.arrow_forward_rounded, size: 14.sp, color: primaryOrange),
        ],
      ),
    );
  }
}
