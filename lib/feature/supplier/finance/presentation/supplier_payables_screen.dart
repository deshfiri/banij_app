import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import 'controllers/supplier_payables_controller.dart';
import 'widgets/supplier_payables/supplier_load_more_payables.dart';
import 'widgets/supplier_payables/supplier_payable_shimmer.dart';
import 'widgets/supplier_payables/supplier_payable_tile.dart';
import 'widgets/supplier_payables/supplier_payable_total_cards.dart';

/// Supplier payables: the standard header, the Pending / Eligible / Settled
/// totals (tap one to filter the list to it) and the paged payables list.
/// Pass a [controller] to drive it from outside (tests); otherwise it
/// creates one and loads on open.
class SupplierPayablesScreen extends StatelessWidget {
  final SupplierPayablesController? controller;

  const SupplierPayablesScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierPayablesView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierPayablesController()..refresh(),
      child: const _SupplierPayablesView(),
    );
  }
}

/// The page: the header and the payables below it.
class _SupplierPayablesView extends StatelessWidget {
  const _SupplierPayablesView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_payables'.tr,
              subtitle: 'supplier_payables_subtitle'.tr,
            ),
            const Expanded(child: _PayablesContent()),
          ],
        ),
      ),
    );
  }
}

/// Totals and the active filter on top of the rows (or a loading, error
/// or empty state), all in one scroll so pull to refresh works anywhere.
class _PayablesContent extends StatelessWidget {
  const _PayablesContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierPayablesController>();

    return RefreshIndicator(
      color: primaryOrange,
      backgroundColor: AppColorsTheme.cardBg(context),
      onRefresh: () => controller.refresh(showLoader: false),
      child: _buildList(context, controller),
    );
  }

  Widget _buildList(
    BuildContext context,
    SupplierPayablesController controller,
  ) {
    final padding = EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h);
    const header = _PayablesListHeader();

    final items = controller.items;
    if (items.isEmpty) {
      final List<Widget> state;
      if (controller.isLoading) {
        state = [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) UIHelper.verticalSpace(10.h),
            const SupplierPayableShimmer(),
          ],
        ];
      } else if (controller.error != null) {
        state = [
          SizedBox(
            height: 240.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_payables_load_error'.tr,
              subtitle: controller.error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => controller.loadList(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ];
      } else {
        state = [
          SizedBox(
            height: 240.h,
            child: EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              message: 'supplier_payables_empty'.tr,
            ),
          ),
        ];
      }
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [header, ...state],
      );
    }

    final showFooter =
        controller.hasMore ||
        controller.isLoadingMore ||
        controller.loadMoreFailed;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: 1 + items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, index) =>
          index == 0 ? const SizedBox.shrink() : UIHelper.verticalSpace(10.h),
      itemBuilder: (context, index) {
        if (index == 0) return header;
        final row = index - 1;
        if (row >= items.length) {
          return SupplierLoadMorePayables(
            isLoading: controller.isLoadingMore,
            failed: controller.loadMoreFailed,
            onTap: controller.loadMore,
          );
        }
        final payable = items[row];
        return SupplierPayableTile(
          payable: payable,
          onTap: () => Navigator.pushNamed(
            context,
            Routes.supplierPayableDetailScreen,
            arguments: payable.id.isNotEmpty ? payable.id : payable.reference,
          ),
        );
      },
    );
  }
}

/// The stage totals (tap one to filter the list to it) and, while the list
/// is filtered, the pill that shows all again.
class _PayablesListHeader extends StatelessWidget {
  const _PayablesListHeader();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierPayablesController>();
    final activeStage = SupplierPayableStage.of(controller.selectedStatus);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SupplierPayableTotalCards(
          totalFor: controller.totalFor,
          selected: controller.selectedStatus,
          onSelect: controller.toggleStatus,
        ),
        if (activeStage != null) ...[
          UIHelper.verticalSpace(12.h),
          SupplierPayableFilterPill(
            stage: activeStage,
            onClear: () => controller.loadList(status: ''),
          ),
        ],
        UIHelper.verticalSpace(16.h),
      ],
    );
  }
}
