import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import 'controllers/supplier_stock_controller.dart';
import 'widgets/supplier_stock/supplier_stock_error_banner.dart';
import 'widgets/supplier_stock/supplier_stock_offer_card.dart';

/// Stock (Operations › Stock): every offer's current quantity with a form
/// to send a stock update and the latest updates. Pass a [controller] to
/// drive it from outside (tests); otherwise it creates one and loads on
/// open.
class SupplierStockScreen extends StatelessWidget {
  final SupplierStockController? controller;

  const SupplierStockScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierStockView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierStockController()..refresh(),
      child: const _SupplierStockView(),
    );
  }
}

/// The page: the header and the offers below it.
class _SupplierStockView extends StatelessWidget {
  const _SupplierStockView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'supplier_stock_title'.tr,
            subtitle: 'supplier_stock_subtitle'.tr,
          ),
          const Expanded(child: _StockContent()),
        ],
      ),
    );
  }
}

/// A spinner on the first load, the error or empty message in its place,
/// else each offer's card (below a banner when a reload failed); with pull
/// to refresh.
class _StockContent extends StatelessWidget {
  const _StockContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierStockController>();
    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.refresh,
      child: _stockList(controller),
    );
  }

  Widget _stockList(SupplierStockController controller) {
    if (controller.isLoading && controller.offers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 300.h,
            child: const Center(
              child: CircularProgressIndicator(color: primaryOrange),
            ),
          ),
        ],
      );
    }

    if (controller.error != null && controller.offers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_stock_load_error'.tr,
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

    if (controller.offers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 280.h,
            child: EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              message: 'supplier_stock_empty'.tr,
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 30.h),
      itemCount: controller.offers.length + (controller.error == null ? 0 : 1),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(13.h),
      itemBuilder: (context, index) {
        if (index == 0 && controller.error != null) {
          return SupplierStockErrorBanner(message: controller.error!);
        }
        final offerIndex = index - (controller.error == null ? 0 : 1);
        final offer = controller.offers[offerIndex];
        return SupplierStockOfferCard(
          key: ValueKey(offer.id),
          offer: offer,
          isSubmitting: controller.submittingOfferIds.contains(offer.id),
          onSubmit: (quantity, note) => controller.submitUpdate(
            offerId: offer.id,
            quantity: quantity,
            note: note,
          ),
        );
      },
    );
  }
}
