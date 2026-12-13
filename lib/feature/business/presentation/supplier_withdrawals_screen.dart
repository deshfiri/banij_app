import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/supplier_withdrawal_model.dart';
import 'controllers/supplier_withdrawals_controller.dart';
import 'widgets/supplier_withdrawals/supplier_withdrawal_card.dart';
import 'widgets/supplier_withdrawals/supplier_withdrawal_request_sheet.dart';
import 'widgets/supplier_withdrawals/supplier_withdrawal_shimmer.dart';

/// Withdrawals: the supplier's withdrawal requests with a search, each
/// opening its detail, and a button that opens the request sheet. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// and loads on open.
class SupplierWithdrawalsScreen extends StatelessWidget {
  final SupplierWithdrawalsController? controller;

  const SupplierWithdrawalsScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierWithdrawalsView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierWithdrawalsController()..refresh(),
      child: const _SupplierWithdrawalsView(),
    );
  }
}

/// The page: the header, the search box, the withdrawals and the button
/// that opens the request sheet.
class _SupplierWithdrawalsView extends StatelessWidget {
  const _SupplierWithdrawalsView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_withdrawals_title'.tr,
              subtitle: 'supplier_withdrawals_subtitle'.tr,
            ),
            UIHelper.verticalSpace(14.h),
            const _WithdrawalsSearchField(),
            UIHelper.verticalSpace(14.h),
            const Expanded(child: _WithdrawalsContent()),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _WithdrawalsActions.openRequestSheet(context),
          tooltip: 'supplier_withdrawal_request'.tr,
          shape: const CircleBorder(),
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 4,
          child: Semantics(
            label: 'supplier_withdrawal_request'.tr,
            button: true,
            child: const Icon(Icons.payments_outlined, size: 24),
          ),
        ),
      ),
    );
  }
}

/// The search box; what is typed filters the withdrawals on the device.
class _WithdrawalsSearchField extends StatelessWidget {
  const _WithdrawalsSearchField();

  @override
  Widget build(BuildContext context) {
    final searchController = context
        .select<SupplierWithdrawalsController, TextEditingController>(
          (c) => c.searchController,
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: HeroSearchField(
        controller: searchController,
        hintText: 'Search withdrawals...'.tr,
        onChanged: (value) =>
            context.read<SupplierWithdrawalsController>().setSearch(value),
        onCleared: () =>
            context.read<SupplierWithdrawalsController>().setSearch(''),
      ),
    );
  }
}

/// The placeholder while loading, then the withdrawals matching the search
/// (or why there are none), with pull to refresh.
class _WithdrawalsContent extends StatelessWidget {
  const _WithdrawalsContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierWithdrawalsController>();
    final filtered = controller.visibleWithdrawals;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: controller.isLoading
          ? const SupplierWithdrawalShimmer()
          : filtered.isEmpty
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: EmptyStateWidget(
                    icon: Icons.payments_outlined,
                    message: controller.search.isEmpty
                        ? 'No withdrawals yet'.tr
                        : 'No matching withdrawals'.tr,
                  ),
                ),
              ),
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
              itemBuilder: (_, index) => SupplierWithdrawalCard(
                withdrawal: filtered[index],
                onTap: filtered[index].id.isEmpty
                    ? null
                    : () => _WithdrawalsActions.openDetail(
                        context,
                        filtered[index],
                      ),
              ),
            ),
    );
  }
}

/// What the buttons do: a card opens its withdrawal; the request button
/// loads the options, opens the sheet with them and reloads the list once
/// a request is sent.
abstract final class _WithdrawalsActions {
  static void openDetail(
    BuildContext context,
    SupplierWithdrawalModel withdrawal,
  ) {
    Navigator.pushNamed(
      context,
      Routes.supplierWithdrawalDetailScreen,
      arguments: withdrawal.id,
    );
  }

  static Future<void> openRequestSheet(BuildContext context) async {
    final controller = context.read<SupplierWithdrawalsController>();
    await controller.loadOptions();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SupplierWithdrawalRequestSheet(
        options: controller.options,
        isLoading: controller.isLoadingOptions,
        onSubmitted: () => controller.refresh(showLoader: false),
      ),
    );
  }
}
