import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../model/supplier_offer_model.dart';
import 'controllers/supplier_offers_controller.dart';
import 'widgets/supplier_offer_detail/supplier_offer_detail_body.dart';
import 'widgets/supplier_offer_detail/supplier_offer_detail_shimmer.dart';

/// One offer (My products › an offer): its price, product and supply
/// details and rate history. Pass a [controller] to drive it from outside (tests); otherwise
/// it creates one and loads on open.
class SupplierOfferDetailScreen extends StatelessWidget {
  final String offerId;
  final SupplierOfferDetailController? controller;

  const SupplierOfferDetailScreen({super.key, required this.offerId, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _SupplierOfferDetailView());
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierOfferDetailController(offerId)..load(),
      child: const _SupplierOfferDetailView(),
    );
  }
}

/// The page: the header and the offer below it.
class _SupplierOfferDetailView extends StatelessWidget {
  const _SupplierOfferDetailView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: const Column(
          children: [
            _OfferDetailHeader(),
            Expanded(child: _OfferDetailContent()),
          ],
        ),
      ),
    );
  }
}

/// The product name and reference (the generic title until they are
/// known); rebuilt only when the offer changes.
class _OfferDetailHeader extends StatelessWidget {
  const _OfferDetailHeader();

  @override
  Widget build(BuildContext context) {
    final offer = context
        .select<SupplierOfferDetailController, SupplierOfferModel?>(
          (c) => c.offer,
        );
    return HeroPageHeader(
      title: offer?.productName.isNotEmpty == true
          ? offer!.productName
          : 'supplier_offer_detail'.tr,
      subtitle: offer?.reference.isNotEmpty == true
          ? offer!.reference
          : 'supplier_offer_detail_subtitle'.tr,
    );
  }
}

/// The placeholder on the first load, the error or empty message in its
/// place, else the offer; with pull to refresh.
class _OfferDetailContent extends StatelessWidget {
  const _OfferDetailContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierOfferDetailController>();
    final offer = controller.offer;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.load,
      child: controller.isLoading && offer == null
          ? _loadingList()
          : controller.error != null && offer == null
          ? _errorList(controller)
          : offer == null
          ? _emptyList()
          : SupplierOfferDetailBody(offer: offer),
    );
  }

  Widget _loadingList() => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsets.all(20.w),
    children: const [
      SupplierOfferDetailShimmer(),
      SupplierOfferDetailShimmer(),
    ],
  );

  Widget _errorList(SupplierOfferDetailController controller) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(24.w),
      children: [
        SizedBox(
          height: 260.h,
          child: EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            message: 'supplier_offer_detail_error'.tr,
            subtitle: controller.error,
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: controller.load,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('Retry'.tr),
          ),
        ),
      ],
    );
  }

  Widget _emptyList() => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      SizedBox(
        height: 300.h,
        child: EmptyStateWidget(
          icon: Icons.inventory_2_outlined,
          message: 'supplier_offer_detail_empty'.tr,
        ),
      ),
    ],
  );
}
