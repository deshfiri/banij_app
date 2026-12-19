import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../helpers/all_routes.dart';
import '../model/supplier_listing_model.dart';
import 'controllers/supplier_listings_controller.dart';
import 'widgets/supplier_listings/supplier_listings_add_button.dart';
import 'widgets/supplier_listings/supplier_listings_empty.dart';
import 'widgets/supplier_listings/supplier_listings_list.dart';
import 'widgets/supplier_listings/supplier_listings_shimmer.dart';

/// Listing requests: the supplier's listing requests with a search box,
/// each opening its detail, and a button to start a new one. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// and loads on open.
class SupplierListingsScreen extends StatelessWidget {
  final SupplierListingsController? controller;

  const SupplierListingsScreen({super.key, this.controller});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SupplierListingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _SupplierListingsView());
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierListingsController()..refresh(),
      child: const _SupplierListingsView(),
    );
  }
}

/// The page: the header, the search box, the list and the new listing
/// button.
class _SupplierListingsView extends StatelessWidget {
  const _SupplierListingsView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_listings_title'.tr,
              subtitle: 'supplier_listings_subtitle'.tr,
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: const _ListingsSearchField(),
            ),
            UIHelper.verticalSpace(14.h),
            const Expanded(child: _ListingsContent()),
          ],
        ),
        floatingActionButton: SupplierListingsAddButton(
          onPressed: () => _ListingsActions.openNewListing(context),
        ),
      ),
    );
  }
}

/// The search box; its text lives in the controller.
class _ListingsSearchField extends StatelessWidget {
  const _ListingsSearchField();

  @override
  Widget build(BuildContext context) {
    final searchController = context
        .select<SupplierListingsController, TextEditingController>(
          (c) => c.searchController,
        );
    return HeroSearchField(
      controller: searchController,
      hintText: 'Search listings...'.tr,
      onChanged: (value) =>
          context.read<SupplierListingsController>().setSearch(value),
      onCleared: () => context.read<SupplierListingsController>().setSearch(''),
    );
  }
}

/// The placeholder while loading, then the matching listings or the empty
/// state, with pull to refresh.
class _ListingsContent extends StatelessWidget {
  const _ListingsContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierListingsController>();
    final filtered = controller.visibleListings;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: controller.isLoading
          ? const SupplierListingsShimmer()
          : filtered.isEmpty
          ? SupplierListingsEmpty(isSearching: controller.search.isNotEmpty)
          : SupplierListingsList(
              listings: filtered,
              onOpen: (listing) =>
                  _ListingsActions.openListing(context, listing),
            ),
    );
  }
}

/// Where the list goes: a listing's detail, or the new listing form (and
/// back to a reloaded list when it saved).
abstract final class _ListingsActions {
  static void openListing(BuildContext context, SupplierListingModel listing) {
    Navigator.pushNamed(
      context,
      Routes.supplierListingDetailScreen,
      arguments: listing,
    );
  }

  static void openNewListing(BuildContext context) {
    final controller = context.read<SupplierListingsController>();
    Navigator.pushNamed(context, Routes.newSupplierListingScreen).then((value) {
      if (value == true && context.mounted) {
        controller.refresh(showLoader: false);
      }
    });
  }
}
