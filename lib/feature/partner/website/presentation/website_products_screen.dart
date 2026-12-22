import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/circular_add_button.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import 'choose_products_screen.dart';
import 'controllers/website_products_controller.dart';
import 'website_categories_screen.dart';
import 'widgets/edit_website_product_sheet.dart';
import 'widgets/partner_load_more_spinner.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_product_card.dart';
import 'widgets/website_products/website_product_filters.dart';

/// What a website sells (step 6 of the partner websites guide): search and
/// filter its products, publish / unpublish, edit price and details, stop
/// selling, and choose more from the dropshipping catalogue.
class WebsiteProductsScreen extends StatelessWidget {
  final String websiteId;
  final String websiteName;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const WebsiteProductsScreen({
    super.key,
    required this.websiteId,
    required this.websiteName,
    this.api,
  });

  static Future<void> open(
    BuildContext context, {
    required WebsiteDetail website,
    PartnerWebsiteApi? api,
  }) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => WebsiteProductsScreen(
        websiteId: website.id,
        websiteName: website.name,
        api: api,
      ),
    ),
  );

  static Future<void> openById(
    BuildContext context, {
    required String websiteId,
    required String websiteName,
    PartnerWebsiteApi? api,
  }) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => WebsiteProductsScreen(
        websiteId: websiteId,
        websiteName: websiteName,
        api: api,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteProductsController(websiteId, api: api)..refresh(),
      child: _ProductsView(websiteId: websiteId, websiteName: websiteName),
    );
  }
}

/// The page: the header (with Categories), the filters, the products and
/// the Choose products button.
class _ProductsView extends StatelessWidget {
  final String websiteId;
  final String websiteName;

  const _ProductsView({required this.websiteId, required this.websiteName});

  String _subtitle(WebsiteProductsController c) {
    final limit = c.publishing.limit;
    final count = limit == null
        ? '${c.publishing.used} ${'published'.tr}'
        : '${c.publishing.used} ${'of'.tr} $limit ${'published'.tr}';
    return '$websiteName · $count';
  }

  /// Products added on Choose products (`POST`) show at once, then the list
  /// reloads from the server (`GET`) so counts, filters and order are right.
  Future<void> _chooseProducts(BuildContext context) async {
    final controller = context.read<WebsiteProductsController>();
    final added = await ChooseProductsScreen.open(
      context,
      websiteId: websiteId,
      api: controller.api,
    );
    if (!context.mounted || added.isEmpty) return;
    for (final selection in added) {
      controller.addSelection(selection);
    }
    await controller.refresh();
  }

  /// Opens Categories, then reloads them for the edit form.
  Future<void> _openCategories(BuildContext context) async {
    final controller = context.read<WebsiteProductsController>();
    await WebsiteCategoriesScreen.open(
      context,
      websiteId: websiteId,
      websiteName: websiteName,
      api: controller.api,
    );
    if (context.mounted) controller.loadCategories(force: true);
  }

  Future<void> _togglePublished(
    BuildContext context,
    WebsiteProduct product,
  ) async {
    final controller = context.read<WebsiteProductsController>();
    final error = await controller.togglePublished(product);
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
    } else {
      ToastUtil.showSuccessMessage(
        (product.isPublished ? 'Taken off sale.' : 'Now on sale.').tr,
      );
    }
  }

  Future<void> _edit(BuildContext context, WebsiteProduct product) async {
    final controller = context.read<WebsiteProductsController>();
    final categories = await controller.loadCategories();
    if (!context.mounted) return;
    final saved = await EditWebsiteProductSheet.show(
      context,
      product: product,
      categories: categories,
      onSave: (changes) => controller.update(product, changes),
    );
    if (saved) ToastUtil.showSuccessMessage('Product saved.'.tr);
  }

  Future<void> _remove(BuildContext context, WebsiteProduct product) async {
    final controller = context.read<WebsiteProductsController>();
    final ok = await PartnerUi.confirm(
      context,
      title: 'Stop selling this product?'.tr,
      message:
          '${product.name}\n${'It is removed from this website only. The catalogue product is not changed.'.tr}',
      confirmLabel: 'Stop selling'.tr,
      destructive: true,
    );
    if (!ok) return;
    final error = await controller.remove(product);
    if (error != null) {
      ToastUtil.showErrorMessage(error);
    } else {
      ToastUtil.showSuccessMessage('Removed from this website.'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteProductsController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        floatingActionButton: CircularAddButton(
          tooltip: 'Choose products'.tr,
          onPressed: () => _chooseProducts(context),
        ),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Website products'.tr,
              subtitle: _subtitle(c),
              trailing: HeroIconButton(
                icon: Icons.category_outlined,
                tooltip: 'Categories'.tr,
                onTap: () => _openCategories(context),
              ),
            ),
            WebsiteProductFilters(
              searchController: c.searchController,
              onSearchChanged: c.onSearchChanged,
              statuses: c.statuses,
              status: c.status,
              onStatusSelected: c.setStatus,
            ),
            Expanded(
              child: _ProductsList(
                onTogglePublished: (product) =>
                    _togglePublished(context, product),
                onEdit: (product) => _edit(context, product),
                onRemove: (product) => _remove(context, product),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The products with pull to refresh: a spinner on the first load, the
/// error or empty message in their place, else the cards (a grid when wide)
/// and a spinner while more pages remain. Stateful only to own the list's
/// [ScrollController], which loads the next page when the list nears its
/// end.
class _ProductsList extends StatefulWidget {
  final ValueChanged<WebsiteProduct> onTogglePublished;
  final ValueChanged<WebsiteProduct> onEdit;
  final ValueChanged<WebsiteProduct> onRemove;

  const _ProductsList({
    required this.onTogglePublished,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  State<_ProductsList> createState() => _ProductsListState();
}

class _ProductsListState extends State<_ProductsList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        context.read<WebsiteProductsController>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteProductsController>();
    if (c.isLoading && c.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primaryOrange),
      );
    }
    if (c.error != null && c.products.isEmpty) {
      return PartnerErrorView(message: c.error!, onRetry: c.refresh);
    }

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: c.refresh,
      child: c.products.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                UIHelper.verticalSpace(80.h),
                EmptyStateWidget(
                  icon: Icons.inventory_2_outlined,
                  message:
                      (c.search.isNotEmpty || c.status != null
                              ? 'No products match'
                              : 'No products yet')
                          .tr,
                  subtitle: 'Choose products from the catalogue, set their price and publish them.'
                      .tr,
                ),
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                final contentWidth = constraints.maxWidth > 1200
                    ? 1200.0
                    : constraints.maxWidth;
                return Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: wide
                        ? GridView.builder(
                            controller: _scroll,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 96.h),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: constraints.maxWidth >= 1080
                                      ? 3
                                      : 2,
                                  crossAxisSpacing: 12.w,
                                  mainAxisSpacing: 12.h,
                                  mainAxisExtent: 224.h,
                                ),
                            itemCount: c.products.length + (c.hasMore ? 1 : 0),
                            itemBuilder: (_, index) => _gridItem(c, index),
                          )
                        : ListView.builder(
                            controller: _scroll,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 96.h),
                            itemCount: c.products.length + (c.hasMore ? 1 : 0),
                            itemBuilder: (_, index) => _gridItem(c, index),
                          ),
                  ),
                );
              },
            ),
    );
  }

  Widget _gridItem(WebsiteProductsController c, int index) {
    if (index >= c.products.length) {
      return const PartnerLoadMoreSpinner(padding: EdgeInsets.all(16));
    }
    final product = c.products[index];
    return WebsiteProductCard(
      product: product,
      busy: c.isBusy(product.id),
      publishBlocked: c.publishing.isFull,
      onTogglePublished: () => widget.onTogglePublished(product),
      onEdit: () => widget.onEdit(product),
      onRemove: () => widget.onRemove(product),
      accentColor: AccentStripCard.accentAt(index),
    );
  }
}
