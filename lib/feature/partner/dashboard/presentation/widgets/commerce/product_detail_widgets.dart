import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/my_product_model.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Small rounded pill with an icon and label.
class ProductInfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;

  const ProductInfoBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
  });

  /// Badge tinted from a single accent colour (15% fill, 30% border).
  ProductInfoBadge.tinted({super.key, required this.icon, required this.label, required Color color})
      : bgColor = color.withValues(alpha: 0.15),
        textColor = color,
        borderColor = color.withValues(alpha: 0.3);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor, width: 1.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: textColor),
          UIHelper.horizontalSpace(4.w),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Product image with optional category and featured tags and smooth entrance scale/fade animation.
class ProductHeroImage extends StatefulWidget {
  final String? imageUrl;
  final String? imageAlt;
  final String? categoryName;
  final bool isFeatured;

  const ProductHeroImage({
    super.key,
    required this.imageUrl,
    required this.imageAlt,
    required this.categoryName,
    this.isFeatured = false,
  });

  @override
  State<ProductHeroImage> createState() => _ProductHeroImageState();
}

class _ProductHeroImageState extends State<ProductHeroImage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _scaleAnimation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final Animation<double> _fadeAnimation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeIn,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.imageUrl?.trim();
    final category = widget.categoryName?.trim();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              height: 240.h,
              child: AccentStripCard(
                radius: 22,
                padding: EdgeInsets.zero,
                // The photo is cut just inside the card's border.
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21.r),
                  child: image == null || image.isEmpty
                      ? _ProductImagePlaceholder()
                      : Semantics(
                          label: widget.imageAlt,
                          image: true,
                          child: CachedNetworkImage(
                            imageUrl: image,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => _ProductImagePlaceholder(),
                          ),
                        ),
                ),
              ),
            ),
            if (category != null && category.isNotEmpty)
              Positioned(
                top: 14.h,
                left: 14.w,
                right: widget.isFeatured ? 110.w : 14.w,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _ImageTag(icon: Icons.category_outlined, label: category, color: primaryOrange),
                ),
              ),
            if (widget.isFeatured)
              Positioned(
                top: 14.h,
                right: 14.w,
                child: _ImageTag(icon: Icons.star_rounded, label: 'Featured'.tr, color: warningYellow),
              ),
          ],
        ),
      ),
    );
  }
}

/// Solid tag over the product photo (category, Featured), readable on any
/// image.
class _ImageTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _ImageTag({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 10.r, offset: Offset(0, 3.r)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: color),
          UIHelper.horizontalSpace(5.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = AppColorsTheme.innerCardBg(context);
    return Container(
      // A faint warm glow behind the icon, fading into the panel colour.
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 0.9,
          colors: [Color.alphaBlend(primaryOrange.withValues(alpha: isDark ? 0.10 : 0.06), base), base],
        ),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 88.w,
        height: 88.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          shape: BoxShape.circle,
          boxShadow: DashboardCardDecoration.homeShadow(context),
        ),
        child: Icon(Icons.inventory_2_outlined, size: 40.sp, color: primaryOrange),
      ),
    );
  }
}

/// Raised card used for the product's details, prices and ordering, with a
/// coloured strip down its left side (see [AccentStripCard]).
class ProductSectionCard extends StatelessWidget {
  final Widget child;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const ProductSectionCard({super.key, required this.child, this.accentColor = primaryOrange});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AccentStripCard(
        accentColor: accentColor,
        radius: 20,
        padding: EdgeInsets.all(16.w),
        child: child,
      ),
    );
  }
}

/// A product card's heading: an orange icon tile and the title.
class ProductCardTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const ProductCardTitle({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.10),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, size: 17.sp, color: primaryOrange),
        ),
        UIHelper.horizontalSpace(10.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// Displays only pricing, stock, and order limits supplied by the product.
class ProductPriceStockCard extends StatelessWidget {
  final ProductItemModel product;

  const ProductPriceStockCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final wholesale = product.wholesale;
    final partner = product.partnerSelling;
    final stock = wholesale?.inStock?.trim();
    final stockCount = int.tryParse(stock ?? '');
    final stockColor = stockCount == null
        ? AppColorsTheme.textMutedColor(context)
        : stockCount > 0
            ? successGreen
            : errorRed;
    final prices = <(String, PriceModel?)>[
      ('Wholesale price'.tr, wholesale?.price),
      ('Suggested selling price'.tr, partner?.suggestedSellingPrice),
      ('Minimum selling price'.tr, partner?.minimumSellingPrice),
      ('Maximum selling price'.tr, partner?.maximumSellingPrice),
    ].where((entry) => _priceText(entry.$2) != null).toList();
    final hasStock = stock != null && stock.isNotEmpty;
    final minOrder = wholesale?.minOrderQuantity;
    final maxOrder = wholesale?.maxOrderQuantity;
    final rangeText = _orderRangeText(minOrder, maxOrder);

    if (prices.isEmpty && !hasStock && rangeText == null) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);
    // The first price shown large; the others listed in a panel below.
    final headline = prices.isEmpty ? null : prices.first;
    final others = prices.skip(1).toList();

    return ProductSectionCard(
      accentColor: AccentStripCard.accentAt(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (headline != null) ...[
            Text(
              headline.$1,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: muted),
            ),
            SizedBox(height: 2.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _priceText(headline.$2)!,
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: primaryOrange,
                ),
              ),
            ),
          ],
          if (hasStock) ...[
            if (headline != null) UIHelper.verticalSpace(10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: stockColor.withValues(alpha: isDark ? 0.16 : 0.10),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: stockColor.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    stockCount != null && stockCount <= 0
                        ? Icons.remove_circle_outline
                        : Icons.inventory_2_outlined,
                    size: 14.sp,
                    color: stockColor,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      stockCount == null
                          ? stock
                          : '$stock ${'available to order'.tr}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: stockColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (others.isNotEmpty) ...[
            UIHelper.verticalSpace(16.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColorsTheme.innerCardBg(context),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  for (var index = 0; index < others.length; index++) ...[
                    if (index > 0)
                      Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6)),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              others[index].$1,
                              style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w500, color: muted),
                            ),
                          ),
                          UIHelper.horizontalSpace(8.w),
                          Text(
                            _priceText(others[index].$2)!,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColorsTheme.textMainColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (rangeText != null) ...[
            if (prices.isNotEmpty || hasStock) UIHelper.verticalSpace(14.h),
            Row(
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: infoBlue.withValues(alpha: isDark ? 0.18 : 0.10),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(Icons.straighten_rounded, size: 17.sp, color: infoBlue),
                ),
                UIHelper.horizontalSpace(10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order quantity'.tr,
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: muted),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        rangeText,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String? _priceText(PriceModel? price) {
    final formatted = price?.formatted?.trim();
    if (formatted != null && formatted.isNotEmpty) return formatted;
    final amount = price?.amount?.trim();
    if (amount == null || amount.isEmpty) return null;
    final currency = price?.currency?.trim();
    return currency == null || currency.isEmpty ? amount : '$currency $amount';
  }

  static String? _orderRangeText(int? min, int? max) {
    if (min != null && max != null) {
      return 'Between @min and @max units'.trParams({
        'min': '$min',
        'max': '$max',
      });
    }
    if (min != null) return 'Minimum order: @min units'.trParams({'min': '$min'});
    if (max != null) return 'Maximum order: @max units'.trParams({'max': '$max'});
    return null;
  }
}

/// "Order this product" card: quantity stepper + Order now / Add to cart / View cart.
class ProductOrderCard extends StatelessWidget {
  final TextEditingController quantityController;
  final int? minOrderQuantity;
  final int? maxOrderQuantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onQuantitySubmitted;
  final VoidCallback onOrderNow;
  final VoidCallback onAddToCart;
  final VoidCallback onViewCart;

  /// Card title; "Order this product" when null.
  final String? title;

  const ProductOrderCard({
    super.key,
    this.title,
    required this.quantityController,
    required this.minOrderQuantity,
    required this.maxOrderQuantity,
    required this.onDecrement,
    required this.onIncrement,
    required this.onQuantitySubmitted,
    required this.onOrderNow,
    required this.onAddToCart,
    required this.onViewCart,
  });

  @override
  Widget build(BuildContext context) {
    final mainColor = AppColorsTheme.textMainColor(context);
    final mutedColor = AppColorsTheme.textMutedColor(context);
    final rangeText = ProductPriceStockCard._orderRangeText(
      minOrderQuantity,
      maxOrderQuantity,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ProductSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductCardTitle(icon: Icons.shopping_cart_outlined, title: title ?? 'Order this product'.tr),
          UIHelper.verticalSpace(16.h),
          Text(
            'Quantity to order'.tr,
            style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: mainColor),
          ),
          UIHelper.verticalSpace(8.h),
          // One stepper: − [quantity] +
          Container(
            height: 52.h,
            padding: EdgeInsets.all(5.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Row(
              children: [
                _StepButton(icon: Icons.remove_rounded, onTap: onDecrement),
                Expanded(
                  child: TextField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    onEditingComplete: () {
                      onQuantitySubmitted();
                      FocusScope.of(context).unfocus();
                    },
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800, color: mainColor),
                    decoration: const InputDecoration(border: InputBorder.none, isCollapsed: true),
                  ),
                ),
                _StepButton(icon: Icons.add_rounded, onTap: onIncrement, filled: true),
              ],
            ),
          ),
          if (rangeText != null) ...[
            UIHelper.verticalSpace(8.h),
            Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 13.sp, color: mutedColor),
                UIHelper.horizontalSpace(5.w),
                Expanded(
                  child: Text(rangeText, style: TextStyle(fontSize: 11.5.sp, color: mutedColor)),
                ),
              ],
            ),
          ],
          UIHelper.verticalSpace(18.h),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48.h,
                  child: OutlinedButton.icon(
                    onPressed: onAddToCart,
                    icon: Icon(Icons.shopping_bag_outlined, size: 17.sp),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Add to cart'.tr, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800)),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: primaryOrange.withValues(alpha: isDark ? 0.10 : 0.05),
                      foregroundColor: primaryOrange,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      side: BorderSide(color: primaryOrange.withValues(alpha: 0.55)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                    ),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: Container(
                  height: 48.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    boxShadow: [
                      BoxShadow(
                        color: primaryOrange.withValues(alpha: 0.32),
                        blurRadius: 14.r,
                        offset: Offset(0, 5.r),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: onOrderNow,
                    icon: Icon(Icons.bolt_rounded, size: 18.sp),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Order now'.tr, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryOrange,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      elevation: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(6.h),
          Center(
            child: TextButton.icon(
              onPressed: onViewCart,
              icon: Icon(Icons.shopping_cart_checkout_rounded, size: 16.sp),
              label: Text('View cart'.tr, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
              style: TextButton.styleFrom(foregroundColor: mainColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// − / + of the quantity stepper; [filled] is the orange one.
class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _StepButton({required this.icon, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10.r);
    return Material(
      color: filled ? primaryOrange : AppColorsTheme.cardBg(context),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: 42.w,
          height: double.infinity,
          child: Icon(icon, size: 20.sp, color: filled ? Colors.white : AppColorsTheme.textMainColor(context)),
        ),
      ),
    );
  }
}
