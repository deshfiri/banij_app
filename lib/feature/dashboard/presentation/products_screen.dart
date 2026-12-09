import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_shell.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../constants/image_const.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/home_navigation.dart';
import '../../../helpers/ui_helpers.dart';
import '../../../networks/api_access.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/notification_provider.dart';
import '../model/current_user_model.dart';
import 'widgets/products/product_card_data.dart';
import 'widgets/products/product_grid_card.dart';
import 'widgets/products/product_grid_shimmer.dart';
import 'widgets/products/product_list_type.dart';
import 'widgets/products/product_type_tab_bar.dart';

/// Products: All Products (the catalog) and My Products. Compact, sleek hero
/// header, tab switcher, and product grid.
class ProductsScreen extends StatefulWidget {
  final String title;
  final ProductListType initialType;

  const ProductsScreen({super.key, required this.title, required this.initialType});

  /// [isCatalog] opens on "All Products"; otherwise on "My Products".
  static Future<void> open(BuildContext context, String title, {bool isCatalog = false}) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductsScreen(title: title, initialType: isCatalog ? ProductListType.all : ProductListType.myProducts),
      ),
    );
  }

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late ProductListType _type = widget.initialType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  Future<void> _fetch() {
    final provider = context.read<DashboardProvider>();
    return _type.isCatalog ? provider.fetchCatalogProducts(type: _type.apiType) : provider.fetchMyProducts();
  }

  void _changeType(ProductListType type) {
    if (type == _type) return;
    setState(() => _type = type);
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final products = _products(provider, _type);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            _ProductsHeroHeader(
              title: widget.title,
              subtitle: 'Browse items & manage inventory'.tr,
              imageAsset: giftBoxImage,
              trailing: Consumer<CartProvider>(
                builder: (context, cart, _) => HeroIconButton(
                  icon: Icons.shopping_bag_outlined,
                  tooltip: 'Cart'.tr,
                  badgeCount: cart.totalItemsCount,
                  onTap: () => Navigator.pushNamed(context, Routes.cartScreen),
                ),
              ),
              onBack: () => Navigator.maybePop(context),
              onProfile: () => HomeNavigation.goToAccountTab(context),
            ),
            UIHelper.verticalSpace(14.h),
            ProductTypeTabBar(selectedType: _type, onSelected: _changeType),
            _ResultsBar(count: products.length),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 1100
                      ? 4
                      : constraints.maxWidth >= 720
                      ? 3
                      : 2;
                  return SafeArea(
                    top: false,
                    child: _buildBody(provider.isLoadingProducts, products, crossAxisCount: crossAxisCount),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Products of the active tab, from whichever provider response backs it.
  static List<ProductCardData> _products(DashboardProvider provider, ProductListType type) {
    final List<dynamic> raw = type.isCatalog
        ? provider.catalogResponseModel?.data ?? provider.catalogProductResponse?.data ?? const []
        : provider.myProductResponse?.data ?? const [];
    return raw.map(ProductCardData.from).whereType<ProductCardData>().toList();
  }

  Widget _buildBody(bool isLoading, List<ProductCardData> products, {required int crossAxisCount}) {
    if (isLoading) return ProductGridShimmer(crossAxisCount: crossAxisCount);

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: _fetch,
      child: products.isEmpty
          // Empty state in a scrollable so pull-to-refresh still works.
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: EmptyStateWidget(icon: Icons.inventory_2_outlined, message: 'No products found'.tr),
                ),
              ),
            )
          : GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                mainAxisExtent: ProductGridCard.extent,
              ),
              itemCount: products.length,
              itemBuilder: (_, index) => ProductGridCard(product: products[index], isOwned: !_type.isCatalog),
            ),
    );
  }
}

class _ProductsHeroHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final Widget trailing;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  const _ProductsHeroHeader({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.trailing,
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
                        fontWeight: FontWeight.w900,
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
              SizedBox(width: 8 * scale),
              trailing,
            ],
          ),
        ],
      ),
    );
  }
}

/// "12 products" above the grid.
class _ResultsBar extends StatelessWidget {
  final int count;

  const _ResultsBar({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 8.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 15.h,
            decoration: BoxDecoration(color: primaryOrange, borderRadius: BorderRadius.circular(2.r)),
          ),
          UIHelper.horizontalSpace(8.w),
          Text(
            '@count products'.trParams({'count': '$count'}),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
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
