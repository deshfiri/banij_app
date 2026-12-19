import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../model/supplier_listing_batch_model.dart';
import 'controllers/supplier_listing_batches_controller.dart';
import 'widgets/supplier_listing_batches/supplier_batch_card.dart';
import 'widgets/supplier_listing_batches/supplier_batches_empty.dart';
import 'widgets/supplier_listing_batches/supplier_batches_shimmer.dart';
import 'widgets/supplier_listing_batches/supplier_new_batch_button.dart';

/// Listing batches (Operations › Listing batches): the supplier's batches
/// with a search box; tapping one opens it and the button starts a new
/// one. Pass a [controller] to drive it from outside (tests); otherwise it
/// creates one and loads on open.
class SupplierListingBatchesScreen extends StatelessWidget {
  final SupplierListingBatchesController? controller;

  const SupplierListingBatchesScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierListingBatchesView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierListingBatchesController()..refresh(),
      child: const _SupplierListingBatchesView(),
    );
  }
}

/// The page: the header, the search box, the batches and the new batch
/// button.
class _SupplierListingBatchesView extends StatelessWidget {
  const _SupplierListingBatchesView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_batches_title'.tr,
              subtitle: 'supplier_batches_subtitle'.tr,
            ),
            UIHelper.verticalSpace(14.h),
            const _BatchesSearch(),
            UIHelper.verticalSpace(14.h),
            const Expanded(child: _BatchesContent()),
          ],
        ),
        floatingActionButton: SupplierNewBatchButton(
          onPressed: () => _BatchesActions.openNewBatch(context),
        ),
      ),
    );
  }
}

/// The search box; typing filters the loaded batches.
class _BatchesSearch extends StatelessWidget {
  const _BatchesSearch();

  @override
  Widget build(BuildContext context) {
    final searchController = context
        .select<SupplierListingBatchesController, TextEditingController>(
          (c) => c.searchController,
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: HeroSearchField(
        controller: searchController,
        hintText: 'Search batches...'.tr,
        onChanged: (value) =>
            context.read<SupplierListingBatchesController>().setSearch(value),
        onCleared: () =>
            context.read<SupplierListingBatchesController>().setSearch(''),
      ),
    );
  }
}

/// The placeholders while loading, then the batches matching the search
/// (or why there are none), with pull to refresh.
class _BatchesContent extends StatelessWidget {
  const _BatchesContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierListingBatchesController>();
    final filtered = controller.visibleBatches;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.refresh,
      child: controller.isLoading
          ? const SupplierBatchesShimmer()
          : filtered.isEmpty
          ? SupplierBatchesEmpty(
              message: controller.search.isEmpty
                  ? 'No listing batches yet'.tr
                  : 'No matching batches'.tr,
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
              itemBuilder: (_, index) => SupplierBatchCard(
                batch: filtered[index],
                onTap: () =>
                    _BatchesActions.openBatch(context, filtered[index]),
              ),
            ),
    );
  }
}

/// Where the buttons go. Each reloads the batches when the screen it opened
/// closes with true (a batch was created, or archived).
abstract final class _BatchesActions {
  static void openNewBatch(BuildContext context) {
    Navigator.pushNamed(context, Routes.newSupplierListingBatchScreen).then((
      created,
    ) {
      if (created == true && context.mounted) {
        context.read<SupplierListingBatchesController>().refresh();
      }
    });
  }

  static void openBatch(BuildContext context, SupplierListingBatchModel batch) {
    Navigator.pushNamed(
      context,
      Routes.supplierListingBatchDetailScreen,
      arguments: batch,
    ).then((archived) {
      if (archived == true && context.mounted) {
        context.read<SupplierListingBatchesController>().refresh();
      }
    });
  }
}
