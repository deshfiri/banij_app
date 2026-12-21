import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/side_menu.dart';
import '../../../../constants/color.dart';
import '../../../../providers/supplier_dashboard_provider.dart';
import '../../../shared/account/presentation/account_screen.dart';
import '../../../shared/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';
import '../../../shared/finance/presentation/finance_screen.dart';
import 'supplier_operations_screen.dart';
import 'widgets/supplier_dashboard/supplier_home_tab.dart';
import '../../../shared/drawer/presentation/widgets/supplier_drawer_widget.dart';

class SupplierDashboardScreen extends StatefulWidget {
  const SupplierDashboardScreen({super.key});

  @override
  State<SupplierDashboardScreen> createState() => _SupplierDashboardScreenState();
}

class _SupplierDashboardScreenState extends State<SupplierDashboardScreen> {
  final GlobalKey<SideMenuState> _sideMenuKey = GlobalKey<SideMenuState>();

  void _openDrawer() => _sideMenuKey.currentState?.open();

  void _closeDrawer() => _sideMenuKey.currentState?.close();

  void _openAccountTab() => context.read<SupplierDashboardProvider>().setBottomNavIndex(4);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SupplierDashboardProvider>();

    return SideMenu(
      key: _sideMenuKey,
      menu: SupplierDrawerWidget(
        isSupplier: true,
        activeDrawerItem: provider.activeDrawerItem,
        onItemSelect: (item) {
          provider.setActiveDrawerItem(item);
        },
        onCloseDrawer: _closeDrawer,
      ),
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        // As on the partner dashboard: the tabs scroll on behind the
        // floating glass bar; each tab pads its end by
        // CustomBottomNavBar.contentClearance.
        extendBody: true,
        body: SafeArea(
          top: false,
          bottom: false,
          child: IndexedStack(
            index: provider.currentIndex,
            children: [
              // Index 0: Supplier Dashboard Home View
              SupplierHomeTab(onOpenDrawer: _openDrawer, onOpenAccount: _openAccountTab),

              // Index 1: Finance Tab
              FinanceScreenBody(onOpenDrawer: _openDrawer, onProfileTap: _openAccountTab),

              // Index 2: Quick Action Placeholder
              const SizedBox.shrink(),

              // Index 3: Operations Tab
              SupplierOperationsScreenBody(onOpenDrawer: _openDrawer, onProfileTap: _openAccountTab),

              // Index 4: Account Tab
              AccountScreenBody(
                initialTab: 'supplier',
                onOpenDrawer: _openDrawer,
              ),
            ],
          ),
        ),

        // Custom Bottom Navigation Bar
        bottomNavigationBar: CustomBottomNavBar(
          isSupplier: true,
          currentIndex: provider.currentIndex == 2 ? 0 : provider.currentIndex,
          onTap: (index) {
            if (index == CustomBottomNavBar.quickActionIndex) {
              // Centre (settings) button: the Account tab, where the
              // supplier's profile, appearance and language settings live.
              _openAccountTab();
              return;
            }
            provider.setBottomNavIndex(index);
          },
        ),
      ),
    );
  }
}
