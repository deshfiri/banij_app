import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/supplier_allocation_model.dart';
import 'controllers/supplier_allocations_controller.dart';
import 'widgets/supplier_allocations/supplier_allocation_card.dart';

/// Allocated orders (Operations › Allocated orders): the order lines
/// allocated to the supplier, newest first, with the supplier's rate and
/// payable; tapping a line opens its payable. Pass a [controller] to drive
/// it from outside (tests); otherwise it creates one and loads on open.
class SupplierAllocationsScreen extends StatelessWidget {
  final SupplierAllocationsController? controller;

  const SupplierAllocationsScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _SupplierAllocationsView());
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierAllocationsController()..refresh(),
      child: const _SupplierAllocationsView(),
    );
  }
}

class _SupplierAllocationsView extends StatelessWidget {
  const _SupplierAllocationsView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierAllocationsController>();
    final total = controller.total;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_op_allocations'.tr,
              subtitle: 'supplier_allocations_subtitle'.tr,
              trailing: total == null ? null : HeroCountPill(label: 'supplier_allocations_count'.trParams({'count': '$total'})),
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                backgroundColor: AppColorsTheme.cardBg(context),
                onRefresh: () => controller.refresh(showLoader: false),
                child: _buildList(context, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, SupplierAllocationsController controller) {
    final padding = EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h);
    final items = controller.items;

    if (items.isEmpty) {
      final List<Widget> state;
      if (controller.isLoading) {
        state = [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) UIHelper.verticalSpace(12.h),
            Container(
              height: 190.h,
              decoration: BoxDecoration(
                color: AppColorsTheme.shimmerBase(context),
                borderRadius: BorderRadius.circular(18.r),
              ),
            ),
          ],
        ];
      } else if (controller.error != null) {
        final error = controller.error!;
        state = [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_allocations_load_error'.tr,
              subtitle: error.isEmpty ? null : error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => controller.refresh(),
              style: TextButton.styleFrom(foregroundColor: primaryOrange),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ];
      } else {
        state = [
          SizedBox(
            height: 300.h,
            child: EmptyStateWidget(
              icon: Icons.content_paste_search_outlined,
              message: 'supplier_allocations_empty'.tr,
            ),
          ),
        ];
      }
      return ListView(physics: const AlwaysScrollableScrollPhysics(), padding: padding, children: state);
    }

    final showFooter = controller.hasMore || controller.isLoadingMore || controller.loadMoreFailed;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(12.h),
      itemBuilder: (context, index) {
        if (index >= items.length) return _LoadMore(controller: controller);
        final allocation = items[index];
        return SupplierAllocationCard(allocation: allocation, onTap: _openPayable(context, allocation));
      },
    );
  }

  /// Opens the line's payable; null (not tappable) when it has none.
  static VoidCallback? _openPayable(BuildContext context, SupplierAllocationModel allocation) {
    final payable = allocation.payable;
    if (payable == null) return null;
    final id = payable.id.isNotEmpty ? payable.id : payable.reference;
    if (id.isEmpty) return null;
    return () => Navigator.pushNamed(context, Routes.supplierPayableDetailScreen, arguments: id);
  }
}

class _LoadMore extends StatelessWidget {
  final SupplierAllocationsController controller;

  const _LoadMore({required this.controller});

  @override
  Widget build(BuildContext context) {
    final loading = controller.isLoadingMore;
    final failed = controller.loadMoreFailed;
    return Center(
      child: TextButton.icon(
        onPressed: loading ? null : controller.loadMore,
        style: TextButton.styleFrom(foregroundColor: primaryOrange),
        icon: loading
            ? SizedBox(width: 16.w, height: 16.w, child: const CircularProgressIndicator(strokeWidth: 2))
            : Icon(failed ? Icons.refresh_rounded : Icons.expand_more_rounded),
        label: Text(failed ? 'Retry'.tr : 'supplier_payables_load_more'.tr),
      ),
    );
  }
}
