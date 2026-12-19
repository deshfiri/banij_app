import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../model/supplier_payable_model.dart';
import 'controllers/supplier_payable_detail_controller.dart';
import 'widgets/supplier_payable_detail/supplier_payable_detail_body.dart';
import 'widgets/supplier_payable_detail/supplier_payable_detail_shimmer.dart';

/// One payable: the net amount and status, the product, the amount
/// breakdown, the timeline, and any reversals and status history. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// for [payableId] and loads on open.
class SupplierPayableDetailScreen extends StatelessWidget {
  final String payableId;
  final SupplierPayableDetailController? controller;

  const SupplierPayableDetailScreen({
    super.key,
    required this.payableId,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierPayableDetailView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierPayableDetailController(payableId)..refresh(),
      child: const _SupplierPayableDetailView(),
    );
  }
}

/// The page: the header and the payable below it.
class _SupplierPayableDetailView extends StatelessWidget {
  const _SupplierPayableDetailView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: const Column(
          children: [
            _PayableDetailHeader(),
            Expanded(child: _PayableDetailContent()),
          ],
        ),
      ),
    );
  }
}

/// The product name and reference (the generic title and the id until the
/// payable has them); rebuilt only when the payable changes.
class _PayableDetailHeader extends StatelessWidget {
  const _PayableDetailHeader();

  @override
  Widget build(BuildContext context) {
    final payable = context
        .select<SupplierPayableDetailController, SupplierPayableModel?>(
          (c) => c.payable,
        );
    final payableId = context.select<SupplierPayableDetailController, String>(
      (c) => c.payableId,
    );
    return HeroPageHeader(
      title: payable?.productName.isNotEmpty == true
          ? payable!.productName
          : 'supplier_payable_detail'.tr,
      subtitle: payable?.reference.isNotEmpty == true
          ? payable!.reference
          : payableId,
    );
  }
}

/// The placeholders while the first load runs, the error with Retry when
/// it failed, then the payable, with pull to refresh.
class _PayableDetailContent extends StatelessWidget {
  const _PayableDetailContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierPayableDetailController>();
    final payable = controller.payable;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: controller.isLoading && payable == null
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(20.w),
              children: const [
                SupplierPayableDetailShimmer(),
                SupplierPayableDetailShimmer(),
              ],
            )
          : controller.error != null && payable == null
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(24.w),
              children: [
                SizedBox(
                  height: 260.h,
                  child: EmptyStateWidget(
                    icon: Icons.error_outline_rounded,
                    message: 'supplier_payable_detail_error'.tr,
                    subtitle: controller.error,
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: () => controller.refresh(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text('Retry'.tr),
                  ),
                ),
              ],
            )
          : payable == null
          ? const SizedBox.shrink()
          : SupplierPayableDetailBody(payable: payable),
    );
  }
}
