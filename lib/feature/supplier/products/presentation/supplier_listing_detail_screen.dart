import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/error_message.dart';
import '../../../../helpers/toast.dart';
import '../model/supplier_listing_model.dart';
import 'controllers/supplier_listing_detail_controller.dart';
import 'widgets/supplier_listing_detail/supplier_listing_detail_shimmer.dart';
import 'widgets/supplier_listing_detail/supplier_listing_draft_body.dart';
import 'widgets/supplier_listing_detail/supplier_listing_review_body.dart';
import 'widgets/supplier_listing_detail/supplier_listing_status_badge.dart';

/// A listing request: its variations, and either the submit and archive
/// buttons (a draft) or the read-only review state with its history. It
/// shows [listing] and reloads it on open. Pass a [controller] to drive it
/// from outside (tests); [listing] is then not used.
class SupplierListingDetailScreen extends StatelessWidget {
  final SupplierListingModel listing;
  final SupplierListingDetailController? controller;

  const SupplierListingDetailScreen({
    super.key,
    required this.listing,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierListingDetailView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierListingDetailController(listing)..refresh(),
      child: const _SupplierListingDetailView(),
    );
  }
}

/// The page: the header and the request below it.
class _SupplierListingDetailView extends StatelessWidget {
  const _SupplierListingDetailView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: const Column(
          children: [
            _ListingDetailHeader(),
            Expanded(child: _ListingDetailContent()),
          ],
        ),
      ),
    );
  }
}

/// Product name, reference and status pill; rebuilt only when the listing
/// changes.
class _ListingDetailHeader extends StatelessWidget {
  const _ListingDetailHeader();

  @override
  Widget build(BuildContext context) {
    final listing = context
        .select<SupplierListingDetailController, SupplierListingModel>(
          (c) => c.listing,
        );
    return HeroPageHeader(
      title: listing.productName,
      subtitle: listing.reference,
      badge: SupplierListingStatusBadge(listing: listing),
    );
  }
}

/// The placeholder while loading, then the request under review
/// (read-only) or not (with its buttons when a draft), with pull to
/// refresh.
class _ListingDetailContent extends StatelessWidget {
  const _ListingDetailContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierListingDetailController>();
    final listing = controller.listing;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: controller.isLoading
          ? const SupplierListingDetailShimmer()
          : controller.isUnderReview
          ? SupplierListingReviewBody(
              listing: listing,
              statusColor: supplierListingDetailStatusColor(context, listing),
            )
          : SupplierListingDraftBody(
              listing: listing,
              onSubmit: () => _ListingDetailActions.submit(context),
              onArchive: () => _ListingDetailActions.archive(context),
              isDraft: controller.isDraft,
            ),
    );
  }
}

/// What the draft buttons do: send the request through the controller,
/// say how it went, then reload (after a submit) or close with true (after
/// an archive).
abstract final class _ListingDetailActions {
  static Future<void> submit(BuildContext context) async {
    final controller = context.read<SupplierListingDetailController>();
    try {
      await controller.submit();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('Listing submitted for review'.tr);
      await controller.refresh(showLoader: false);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(error.apiErrorMessage);
    }
  }

  static Future<void> archive(BuildContext context) async {
    final controller = context.read<SupplierListingDetailController>();
    try {
      await controller.archive();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('Draft archived'.tr);
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(error.apiErrorMessage);
    }
  }
}
