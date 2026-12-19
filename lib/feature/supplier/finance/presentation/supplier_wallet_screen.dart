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
import 'controllers/supplier_wallet_controller.dart';
import 'widgets/supplier_wallet/supplier_balance_card.dart';
import 'widgets/supplier_wallet/supplier_ledger_tile.dart';
import 'widgets/supplier_wallet/supplier_payables_card.dart';
import 'widgets/supplier_wallet/supplier_wallet_shimmer.dart';

/// Supplier wallet (the wallet route in a supplier session): the balances
/// with a button to request a withdrawal, the payable totals by stage and
/// the statement. Pass a [controller] to drive it from outside (tests);
/// otherwise it creates one and loads on open.
class SupplierWalletScreen extends StatelessWidget {
  final SupplierWalletController? controller;

  const SupplierWalletScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierWalletView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierWalletController()..refresh(),
      child: const _SupplierWalletView(),
    );
  }
}

/// The page: the header and the wallet below it.
class _SupplierWalletView extends StatelessWidget {
  const _SupplierWalletView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_wallet_title'.tr,
              subtitle: 'supplier_wallet_subtitle'.tr,
            ),
            const Expanded(child: _WalletContent()),
          ],
        ),
      ),
    );
  }
}

/// The placeholder while loading, then the balances, the payable totals
/// and the statement (or why the wallet could not load), with pull to
/// refresh.
class _WalletContent extends StatelessWidget {
  const _WalletContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierWalletController>();
    final wallet = controller.wallet;

    return controller.isLoading
        ? const SupplierWalletShimmer()
        : RefreshIndicator(
            color: primaryOrange,
            onRefresh: () => controller.refresh(showLoader: false),
            child: wallet == null
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: EmptyStateWidget(
                          icon: Icons.account_balance_wallet_outlined,
                          message: 'Could not load your wallet'.tr,
                        ),
                      ),
                    ),
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 28.h),
                    children: [
                      SupplierBalanceCard(
                        wallet: wallet,
                        onRequestWithdrawal: () => Navigator.pushNamed(
                          context,
                          Routes.supplierWithdrawalsScreen,
                        ),
                      ),
                      UIHelper.verticalSpace(14.h),
                      SupplierPayablesCard(wallet: wallet),
                      UIHelper.verticalSpace(22.h),
                      Text(
                        'supplier_wallet_statement'.tr,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                      UIHelper.verticalSpace(10.h),
                      if (wallet.recentEntries.isEmpty)
                        EmptyStateWidget(
                          icon: Icons.receipt_long_outlined,
                          message: 'No wallet transactions yet'.tr,
                        )
                      else
                        for (final entry in wallet.recentEntries)
                          SupplierLedgerTile(entry: entry),
                    ],
                  ),
          );
  }
}
