import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import 'choose_products_screen.dart';
import 'controllers/website_products_controller.dart';
import 'website_categories_screen.dart';
import 'widgets/edit_website_product_sheet.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_product_card.dart';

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

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteProductsController(websiteId, api: api)..refresh(),
      child: _ProductsView(websiteId: websiteId, websiteName: websiteName),
    );
  }
}

class _ProductsView extends StatefulWidget {
  final String websiteId;
  final String websiteName;

  const _ProductsView({required this.websiteId, required this.websiteName});

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;

  WebsiteProductsController get _controller =>
      context.read<WebsiteProductsController>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300)
        _controller.loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _controller.setSearch(value),
    );
  }

  String _subtitle(WebsiteProductsController c) {
    final limit = c.publishing.limit;
    final count = limit == null
        ? '${c.publishing.used} ${'published'.tr}'
        : '${c.publishing.used} ${'of'.tr} $limit ${'published'.tr}';
    return '${widget.websiteName} · $count';
  }

  /// Products added on Choose products (`POST`) show at once, then the list
  /// reloads from the server (`GET`) so counts, filters and order are right.
  Future<void> _chooseProducts() async {
    final added = await ChooseProductsScreen.open(
      context,
      websiteId: widget.websiteId,
      api: _controller.api,
    );
    if (!mounted || added.isEmpty) return;
    for (final selection in added) {
      _controller.addSelection(selection);
    }
    await _controller.refresh();
  }

  Future<void> _togglePublished(WebsiteProduct product) async {
    final error = await _controller.togglePublished(product);
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
    } else {
      ToastUtil.showSuccessMessage(
        (product.isPublished ? 'Taken off sale.' : 'Now on sale.').tr,
      );
    }
  }

  Future<void> _edit(WebsiteProduct product) async {
    final categories = await _controller.loadCategories();
    if (!mounted) return;
    final saved = await EditWebsiteProductSheet.show(
      context,
      product: product,
      categories: categories,
      onSave: (changes) => _controller.update(product, changes),
    );
    if (saved) ToastUtil.showSuccessMessage('Product saved.'.tr);
  }

  Future<void> _remove(WebsiteProduct product) async {
    final ok = await PartnerUi.confirm(
      context,
      title: 'Stop selling this product?'.tr,
      message:
          '${product.name}\n${'It is removed from this website only. The catalogue product is not changed.'.tr}',
      confirmLabel: 'Stop selling'.tr,
      destructive: true,
    );
    if (!ok) return;
    final error = await _controller.remove(product);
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
        backgroundColor: AppColorsTheme.background(context),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _chooseProducts,
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: Text(
            'Choose products'.tr,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Website products'.tr,
              subtitle: _subtitle(c),
              trailing: HeroIconButton(
                icon: Icons.category_outlined,
                tooltip: 'Categories'.tr,
                onTap: () async {
                  await WebsiteCategoriesScreen.open(
                    context,
                    websiteId: widget.websiteId,
                    websiteName: widget.websiteName,
                    api: _controller.api,
                  );
                  if (mounted) _controller.loadCategories(force: true);
                },
              ),
            ),
            _Filters(controller: c, search: _search, onSearch: _onSearch),
            Expanded(child: _list(c)),
          ],
        ),
      ),
    );
  }

  Widget _list(WebsiteProductsController c) {
    if (c.isLoading && c.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primaryOrange),
      );
    }
    if (c.error != null && c.products.isEmpty)
      return PartnerErrorView(message: c.error!, onRetry: c.refresh);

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
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: primaryOrange,
          ),
        ),
      );
    }
    final product = c.products[index];
    return WebsiteProductCard(
      product: product,
      busy: c.isBusy(product.id),
      publishBlocked: c.publishing.isFull,
      onTogglePublished: () => _togglePublished(product),
      onEdit: () => _edit(product),
      onRemove: () => _remove(product),
    );
  }
}

/// Search field and status chips (from the API's `statuses`).
class _Filters extends StatelessWidget {
  final WebsiteProductsController controller;
  final TextEditingController search;
  final ValueChanged<String> onSearch;

  const _Filters({
    required this.controller,
    required this.search,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final statuses = controller.statuses.isNotEmpty
        ? controller.statuses
        : const [
            FilterOption('selected', 'Selected'),
            FilterOption('published', 'Published'),
            FilterOption('unpublished', 'Unpublished'),
          ];

    Widget chip(String label, String? value) {
      final selected = controller.status == value;
      return Padding(
        padding: EdgeInsets.only(right: 8.w),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          selectedColor: primaryOrange,
          backgroundColor: AppColorsTheme.cardBg(context),
          side: BorderSide(
            color: selected
                ? primaryOrange
                : AppColorsTheme.borderColor(context),
          ),
          labelStyle: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : AppColorsTheme.textMainColor(context),
          ),
          onSelected: (_) => controller.setStatus(value),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 1200
            ? 1200.0
            : constraints.maxWidth;
        return Center(
          child: SizedBox(
            width: width,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColorsTheme.cardBg(context),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColorsTheme.borderColor(context),
                  ),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: search,
                      onChanged: onSearch,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search by product name or SKU'.tr,
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: AppColorsTheme.innerCardBg(context),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(color: primaryOrange),
                        ),
                      ),
                    ),
                    UIHelper.verticalSpace(8.h),
                    SizedBox(
                      height: 36.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          chip('All'.tr, null),
                          for (final s in statuses) chip(s.label.tr, s.value),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
