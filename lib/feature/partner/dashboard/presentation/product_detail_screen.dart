import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_shell.dart';
import '../../../../constants/color.dart';
import '../../../../constants/image_const.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/home_navigation.dart';
import '../../../../helpers/toast.dart';
import '../../../../networks/api_access.dart';
import '../../../../providers/cart_provider.dart';
import '../../../../providers/dashboard_provider.dart';
import '../../../../providers/notification_provider.dart';
import '../../../shared/dashboard/model/current_user_model.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../model/my_product_model.dart';
import 'widgets/commerce/add_to_website_sheet.dart';
import 'widgets/commerce/my_product_ownership_card.dart';
import 'widgets/commerce/product_detail_widgets.dart';

/// Route arguments for [ProductDetailScreen] when the product is one the
/// account owns (opened from My Products). A plain [ProductItemModel] still
/// opens the catalog view.
class ProductDetailArgs {
  final ProductItemModel product;
  final bool isOwned;

  const ProductDetailArgs(this.product, {this.isOwned = false});

  /// Reads either argument shape.
  static ProductDetailArgs? from(Object? arguments) => switch (arguments) {
        ProductDetailArgs args => args,
        ProductItemModel product => ProductDetailArgs(product),
        _ => null,
      };
}

/// A product's details. From the catalog: prices, stock and ordering (add to
/// cart / order now). From My Products ([isOwned]): what was bought and at
/// what price, the stock held and reselling prices, then Order again and
/// Add to my website.
class ProductDetailScreen extends StatefulWidget {
  final ProductItemModel? product;

  /// Opened from My Products: ownership details, Order again and Add to my
  /// website.
  final bool isOwned;

  const ProductDetailScreen({super.key, this.product, this.isOwned = false});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final TextEditingController _quantityController;
  bool _isFavorite = false;

  /// The product shown; replaced by the fresh copy from `GET /my-products`
  /// after it was put on or taken off a website.
  late ProductItemModel? _product = widget.product;

  int get _minimumQuantity {
    final minimum = widget.product?.wholesale?.minOrderQuantity ?? 1;
    return minimum > 0 ? minimum : 1;
  }

  int? get _maximumQuantity {
    final maximum = widget.product?.wholesale?.maxOrderQuantity;
    return maximum != null && maximum >= _minimumQuantity ? maximum : null;
  }

  int get _selectedQuantity {
    final parsed = int.tryParse(_quantityController.text);
    if (parsed == null || parsed < _minimumQuantity) return _minimumQuantity;
    final maximum = _maximumQuantity;
    return maximum != null && parsed > maximum ? maximum : parsed;
  }

  @override
  void initState() {
    super.initState();
    final minimum = widget.product?.wholesale?.minOrderQuantity ?? 1;
    _quantityController = TextEditingController(
      text: '${minimum > 0 ? minimum : 1}',
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _incrementQuantity() {
    final current = _selectedQuantity;
    final maximum = _maximumQuantity;
    if (maximum != null && current >= maximum) return;
    setState(() => _quantityController.text = '${current + 1}');
  }

  void _decrementQuantity() {
    final current = _selectedQuantity;
    if (current <= _minimumQuantity) return;
    setState(() => _quantityController.text = '${current - 1}');
  }

  void _normalizeQuantity() {
    final quantity = '$_selectedQuantity';
    if (_quantityController.text == quantity) return;
    _quantityController.value = TextEditingValue(
      text: quantity,
      selection: TextSelection.collapsed(offset: quantity.length),
    );
  }

  void _toggleFavorite() {
    setState(() => _isFavorite = !_isFavorite);
    ToastUtil.showSuccessMessage(
      (_isFavorite ? 'Added to favorites' : 'Removed from favorites').tr,
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final productName = _nonEmpty(product?.name);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            _ProductDetailHeroHeader(
              title: 'Product Details'.tr,
              subtitle: productName ?? 'Item details'.tr,
              imageAsset: giftBoxImage,
              trailing: product == null || widget.isOwned ? null : _headerActions(),
              onBack: () => Navigator.maybePop(context),
              onProfile: () => HomeNavigation.goToAccountTab(context),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: product == null
                    ? Center(
                        child: EmptyStateWidget(
                          icon: Icons.inventory_2_outlined,
                          message: 'Product details unavailable'.tr,
                          subtitle:
                              'Return to the catalog and choose a product.'.tr,
                        ),
                      )
                    : _productContent(context, product, productName),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeroIconButton(
          tooltip: 'Favorite'.tr,
          onTap: _toggleFavorite,
          icon: _isFavorite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
        ),
        SizedBox(width: 8.w),
        Consumer<CartProvider>(
          builder: (context, cart, _) => HeroIconButton(
            icon: Icons.shopping_bag_outlined,
            badgeCount: cart.totalItemsCount,
            onTap: () => Navigator.pushNamed(context, Routes.cartScreen),
          ),
        ),
      ],
    );
  }

  Widget _productContent(
    BuildContext context,
    ProductItemModel product,
    String? productName,
  ) {
    final displayName = productName ?? 'Product name unavailable'.tr;
    final description = _nonEmpty(product.shortDescription);
    final summary = _productSummary(context, product, displayName, description);
    final purchase = widget.isOwned ? _ownedDetails(context, product) : _purchaseDetails(context, product);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: summary),
                        SizedBox(width: 24.w),
                        Expanded(flex: 5, child: purchase),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        summary,
                        SizedBox(height: 18.h),
                        purchase,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _productSummary(
    BuildContext context,
    ProductItemModel product,
    String productName,
    String? description,
  ) {
    final badges = _productBadges(product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductHeroImage(
          imageUrl: _nonEmpty(product.image?.url),
          imageAlt: _nonEmpty(product.image?.alt) ?? productName,
          categoryName: _nonEmpty(product.category),
          isFeatured: product.isFeatured == true,
        ),
        SizedBox(height: 16.h),
        // Name, description and the product's tags in one card.
        ProductSectionCard(
          accentColor: AccentStripCard.accentAt(1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                productName,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.2,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              if (description != null) ...[
                SizedBox(height: 8.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.55,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
              if (badges.isNotEmpty) ...[
                SizedBox(height: 14.h),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6),
                ),
                SizedBox(height: 14.h),
                Wrap(spacing: 8.w, runSpacing: 8.h, children: badges),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _productBadges(ProductItemModel product) {
    final badges = <Widget>[];
    final sku = _nonEmpty(product.sku);
    final brand = _nonEmpty(product.brand);
    final packageScope = _nonEmpty(product.packageScope);
    final ownership = _nonEmpty(product.ownership);

    if (sku != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.qr_code_rounded,
          label: 'SKU: @sku'.trParams({'sku': sku}),
          color: infoBlue,
        ),
      );
    }
    if (brand != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.sell_outlined,
          label: brand,
          color: purpleAccent,
        ),
      );
    }
    if (product.wholesale != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.warehouse_outlined,
          label: 'Wholesale'.tr,
          color: infoBlue,
        ),
      );
    }
    if (product.partnerSelling != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.storefront_outlined,
          label: 'Partner Selling'.tr,
          color: successGreen,
        ),
      );
    }
    if (packageScope != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.inventory_2_outlined,
          label: packageScope,
          color: primaryOrange,
        ),
      );
    }
    if (ownership != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.account_circle_outlined,
          label: ownership,
          color: infoBlue,
        ),
      );
    }
    final purchased = _nonEmpty(product.purchased);
    if (purchased != null) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.shopping_bag_outlined,
          label: 'Purchased: @count'.trParams({'count': purchased}),
          color: successGreen,
        ),
      );
    }
    if (product.variantCount case final int count when count > 0) {
      badges.add(
        ProductInfoBadge.tinted(
          icon: Icons.view_module_outlined,
          label: '$count ${'variants'.tr}',
          color: purpleAccent,
        ),
      );
    }
    return badges;
  }

  Widget _purchaseDetails(BuildContext context, ProductItemModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductPriceStockCard(product: product),
        SizedBox(height: 16.h),
        _orderCard(context, product),
      ],
    );
  }

  /// My Products: what is owned, then Order again (while it can still be
  /// bought wholesale) and Sell on your website.
  Widget _ownedDetails(BuildContext context, ProductItemModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MyProductOwnershipCard(product: product),
        SizedBox(height: 16.h),
        if (product.wholesale != null)
          _orderCard(context, product, title: 'Order again'.tr)
        else
          ProductSectionCard(
            accentColor: AccentStripCard.neutralOf(context),
            child: Text(
              'This product can not be ordered right now.'.tr,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
          ),
        SizedBox(height: 16.h),
        SellOnWebsiteCard(
          onAdd: () => AddToWebsiteSheet.show(
            context,
            product: product,
            onChanged: _reloadOwned,
          ),
        ),
      ],
    );
  }

  /// After a website change: reload My Products (`GET /my-products`) and
  /// show this product's fresh "on sale at" details.
  Future<void> _reloadOwned() async {
    final dashboard = context.read<DashboardProvider>();
    await dashboard.fetchMyProducts();
    if (!mounted) return;
    final slug = _product?.slug;
    final fresh = dashboard.myProductResponse?.data
        ?.where((p) => p.slug == slug)
        .firstOrNull;
    if (fresh != null) setState(() => _product = fresh);
  }

  /// Quantity, Order now and Add to cart (`POST /wholesale/cart/items`).
  Widget _orderCard(
    BuildContext context,
    ProductItemModel product, {
    String? title,
  }) {
    return ProductOrderCard(
      title: title,
      quantityController: _quantityController,
      minOrderQuantity: product.wholesale?.minOrderQuantity,
      maxOrderQuantity: product.wholesale?.maxOrderQuantity,
      onDecrement: _decrementQuantity,
      onIncrement: _incrementQuantity,
      onQuantitySubmitted: _normalizeQuantity,
      onOrderNow: () {
        _normalizeQuantity();
        Navigator.pushNamed(
          context,
          Routes.orderNowScreen,
          arguments: product,
        );
      },
      onAddToCart: () {
        _normalizeQuantity();
        context.read<CartProvider>().addToCart(
          product,
          quantity: _selectedQuantity,
        );
      },
      onViewCart: () => Navigator.pushNamed(context, Routes.cartScreen),
    );
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class _ProductDetailHeroHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final Widget? trailing;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  const _ProductDetailHeroHeader({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    this.trailing,
    required this.onBack,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);

    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder(
            stream: currentUserRxObj.getCurrentUserData,
            builder: (context, snapshot) {
              final user = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data : null;
              return HeroTopBar(
                onBack: onBack,
                unreadCount: context.select<NotificationProvider, int>((p) => p.unreadCount),
                onNotifications: () => Navigator.pushNamed(context, Routes.notificationScreen),
                avatarName: user?.name ?? '',
                onProfile: onProfile,
              );
            },
          ),
          SizedBox(height: 8 * scale),
          Row(
            children: [
              _HeroImageTile(imageAsset: imageAsset),
              SizedBox(width: 12 * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 18 * scale,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2 * scale),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5 * scale,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: 8 * scale),
                trailing!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroImageTile extends StatelessWidget {
  final String imageAsset;

  const _HeroImageTile({required this.imageAsset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.w,
      height: 44.w,
      padding: EdgeInsets.all(5.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Image.asset(
        imageAsset,
        fit: BoxFit.contain,
      ),
    );
  }
}
