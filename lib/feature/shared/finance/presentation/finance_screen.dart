import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../constants/color.dart';
import '../../../../constants/image_const.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/auth_routing.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/dashboard_provider.dart';
import '../../../../providers/supplier_dashboard_provider.dart';
import '../../dashboard/presentation/widgets/quick_access_section_widget.dart';
import 'widgets/finance_tab/finance_action.dart';
import 'widgets/finance_tab/finance_hero_header.dart';
import '../../dashboard/presentation/widgets/custom_bottom_nav_bar.dart';

/// Finance tab: hero header and a grid of finance shortcuts
/// (wallet, withdrawals, payout methods, invoices, receipts).
class FinanceScreenBody extends StatelessWidget {
  final VoidCallback? onOpenDrawer;

  /// Switches the host's bottom nav to Account. Both dashboard providers are
  /// registered app-wide, so the host must say which one owns this tab.
  final VoidCallback? onProfileTap;

  const FinanceScreenBody({super.key, this.onOpenDrawer, this.onProfileTap});

  void _handleProfileTap(BuildContext context) {
    if (onProfileTap != null) {
      onProfileTap!();
      return;
    }
    try {
      final dashProvider = Provider.of<DashboardProvider>(
        context,
        listen: false,
      );
      dashProvider.setBottomNavIndex(4);
      return;
    } catch (_) {}
    try {
      final supplierProvider = Provider.of<SupplierDashboardProvider>(
        context,
        listen: false,
      );
      supplierProvider.setBottomNavIndex(4);
      return;
    } catch (_) {}
    Navigator.pushNamed(context, Routes.accountScreen);
  }

  @override
  Widget build(BuildContext context) {
    final isSupplier = AuthRouting.hasSupplierSession;
    final actions = FinanceAction.all.where(
      (action) => !isSupplier || action.showForSupplier,
    );
    final tiles = [
      for (final action in actions)
        QuickAccessTile(
          title: action.titleKey.tr,
          iconAsset: action.iconAsset,
          onTap: () => action.open(context),
        ),
    ];
    if (isSupplier) {
      tiles.insert(
        2,
        QuickAccessTile(
          title: 'supplier_payables'.tr,
          iconAsset: walletModuleIconAsset,
          onTap: () =>
              Navigator.pushNamed(context, Routes.supplierPayablesScreen),
        ),
      );
    }

    return Container(
      color: AppColorsTheme.pageBackground(context),
      child: Column(
        children: [
          FinanceHeroHeader(
            onOpenDrawer: onOpenDrawer,
            onProfileTap: () => _handleProfileTap(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 50.h + CustomBottomNavBar.contentClearance(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardSectionHeader(title: 'Finance tools'.tr),
                  UIHelper.verticalSpace(20.h),
                  QuickAccessGrid(
                    padding: EdgeInsets.fromLTRB(8.w, 0.h, 0.w, 10.h),
                    tiles: tiles,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
