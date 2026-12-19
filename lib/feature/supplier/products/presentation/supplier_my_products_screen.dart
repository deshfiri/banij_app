import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../model/supplier_offer_model.dart';
import 'controllers/supplier_offers_controller.dart';
import 'widgets/supplier_my_products/supplier_offer_card.dart';
import 'widgets/supplier_my_products/supplier_offer_card_shimmer.dart';
import 'widgets/supplier_my_products/supplier_offer_list_footer.dart';
import 'widgets/supplier_my_products/supplier_product_filter_chip.dart';
import 'widgets/supplier_my_products/supplier_products_summary_card.dart';

/// My products (Operations › My products): the supplier's offers with
/// search, an active/inactive filter and paging on scroll. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// and loads on open.
class SupplierMyProductsScreen extends StatelessWidget {
  final SupplierOffersController? controller;

  const SupplierMyProductsScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _SupplierMyProductsView());
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierOffersController()..refresh(),
      child: const _SupplierMyProductsView(),
    );
  }
}

/// The page: the header, the search box, the summary card, the filter
/// chips and the offers.
class _SupplierMyProductsView extends StatelessWidget {
  const _SupplierMyProductsView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_op_products'.tr,
              subtitle: 'supplier_my_products_subtitle'.tr,
            ),
            const _ProductsSearch(),
            const _ProductsSummary(),
            const _ProductsFilters(),
            const Expanded(child: _ProductsList()),
          ],
        ),
      ),
    );
  }
}

/// The search box: typing filters the offers once it pauses; clearing
/// shows them all at once.
class _ProductsSearch extends StatelessWidget {
  const _ProductsSearch();

  @override
  Widget build(BuildContext context) {
    final searchController = context
        .select<SupplierOffersController, TextEditingController>(
          (c) => c.searchController,
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 0),
      child: HeroSearchField(
        controller: searchController,
        hintText: 'supplier_my_products_search'.tr,
        onChanged: (value) =>
            context.read<SupplierOffersController>().onSearchChanged(value),
        onCleared: () => context.read<SupplierOffersController>().clearSearch(),
      ),
    );
  }
}

/// Products, preferred products and available units over every loaded
/// offer; rebuilt only when those figures change.
class _ProductsSummary extends StatelessWidget {
  const _ProductsSummary();

  @override
  Widget build(BuildContext context) {
    final (
      productCount,
      preferredCount,
      stockCount,
      isLoading,
    ) = context.select<SupplierOffersController, (int, int, int, bool)>(
      (c) => (
        c.offers.length,
        c.offers.where((offer) => offer.isPreferred).length,
        c.offers.fold<int>(0, (sum, offer) => sum + offer.availableQuantity),
        c.isLoading && c.offers.isEmpty,
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      child: SupplierProductsSummaryCard(
        productCount: productCount,
        preferredCount: preferredCount,
        availableUnits: stockCount,
        isLoading: isLoading,
      ),
    );
  }
}

/// The All / Active / Inactive chips.
class _ProductsFilters extends StatelessWidget {
  const _ProductsFilters();

  @override
  Widget build(BuildContext context) {
    final filter = context
        .select<SupplierOffersController, SupplierOfferFilter>(
          (c) => c.filter,
        );
    void setFilter(SupplierOfferFilter value) =>
        context.read<SupplierOffersController>().setFilter(value);

    return SizedBox(
      height: 48.h,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 2.h),
        scrollDirection: Axis.horizontal,
        children: [
          SupplierProductFilterChip(
            label: 'supplier_my_products_all'.tr,
            selected: filter == SupplierOfferFilter.all,
            onTap: () => setFilter(SupplierOfferFilter.all),
          ),
          SupplierProductFilterChip(
            label: 'supplier_my_products_active'.tr,
            selected: filter == SupplierOfferFilter.active,
            onTap: () => setFilter(SupplierOfferFilter.active),
          ),
          SupplierProductFilterChip(
            label: 'supplier_my_products_inactive'.tr,
            selected: filter == SupplierOfferFilter.inactive,
            onTap: () => setFilter(SupplierOfferFilter.inactive),
          ),
        ],
      ),
    );
  }
}

/// The offers with pull to refresh: placeholders on the first load, the
/// error or empty message in their place, else the cards and a load-more
/// footer. Stateful only to own the list's [ScrollController], which loads
/// the next page when the list nears its end.
class _ProductsList extends StatefulWidget {
  const _ProductsList();

  @override
  State<_ProductsList> createState() => _ProductsListState();
}

class _ProductsListState extends State<_ProductsList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNearEnd);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreWhenNearEnd)
      ..dispose();
    super.dispose();
  }

  void _loadMoreWhenNearEnd() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 280) {
      context.read<SupplierOffersController>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierOffersController>();
    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.refresh,
      child: _buildOfferList(context, controller, controller.visibleOffers),
    );
  }

  Widget _buildOfferList(
    BuildContext context,
    SupplierOffersController controller,
    List<SupplierOfferModel> offers,
  ) {
    if (controller.isLoading && controller.offers.isEmpty) {
      return ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
        itemCount: 4,
        separatorBuilder: (_, _) => UIHelper.verticalSpace(12.h),
        itemBuilder: (_, _) => const SupplierOfferCardShimmer(),
      );
    }

    if (controller.error != null && controller.offers.isEmpty) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_my_products_error'.tr,
              subtitle: controller.error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: controller.refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ],
      );
    }

    if (offers.isEmpty) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              message: controller.search.isEmpty &&
                      controller.filter == SupplierOfferFilter.all
                  ? 'supplier_my_products_empty'.tr
                  : 'supplier_my_products_no_match'.tr,
            ),
          ),
        ],
      );
    }

    final showFooter = controller.hasMore || controller.error != null;
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
      itemCount: offers.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(12.h),
      itemBuilder: (context, index) {
        if (index >= offers.length) {
          return SupplierOfferListFooter(
            isLoading: controller.isLoadingMore,
            failed: controller.error != null,
            onTap: controller.error != null
                ? controller.refresh
                : controller.loadMore,
          );
        }
        final offer = offers[index];
        return SupplierOfferCard(
          offer: offer,
          onTap: () => Navigator.pushNamed(
            context,
            Routes.supplierOfferDetailScreen,
            arguments: offer.id,
          ),
        );
      },
    );
  }
}
