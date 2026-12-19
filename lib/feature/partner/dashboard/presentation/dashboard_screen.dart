import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/side_menu.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../providers/dashboard_provider.dart';
import '../../../shared/account/presentation/account_screen.dart';
import '../../business/presentation/business_screen.dart';
import '../../../shared/drawer/presentation/widgets/supplier_drawer_widget.dart';
import '../../../shared/finance/presentation/finance_screen.dart';
import '../../../shared/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';
import 'widgets/account_setup/account_setup_view.dart';
import 'widgets/dashboard_hub_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  final GlobalKey<SideMenuState> _sideMenuKey = GlobalKey<SideMenuState>();

  void _openDrawer() => _sideMenuKey.currentState?.open();

  void _closeDrawer() => _sideMenuKey.currentState?.close();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Where this account is now (it may have been approved since, or
    // another account may have signed in).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DashboardProvider>().refreshAccountSetup();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Approval usually happens while the app is in the background: check
  /// again on return so the dashboard unlocks without a restart.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final provider = context.read<DashboardProvider>();
    if (!provider.isActivated) provider.refreshAccountSetup();
  }

  /// Home tab: the dashboard once the account is activated (approved and
  /// paid); Account setup (KYC → package → approval) until then.
  Widget _buildDashboardTab(DashboardProvider dashboardProvider) => dashboardProvider.isActivated
      ? DashboardHubWidget(onOpenDrawer: _openDrawer)
      : const AccountSetupView();

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();

    return SideMenu(
      key: _sideMenuKey,
      menu: SupplierDrawerWidget(
        activeDrawerItem: 'Dashboard',
        onItemSelect: (item) {
          if (item == 'Dashboard') dashboardProvider.setBottomNavIndex(0);
        },
        onCloseDrawer: _closeDrawer,
      ),
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        // The tabs scroll on behind the floating glass bar; each tab pads
        // its end by CustomBottomNavBar.contentClearance.
        extendBody: true,
        body: SafeArea(
          top: false,
          bottom: false,
          child: IndexedStack(
            index: dashboardProvider.currentIndex,
            children: [
              // Index 0: Dashboard Tab
              _buildDashboardTab(dashboardProvider),

              // Index 1: Finance Tab
              FinanceScreenBody(onOpenDrawer: _openDrawer),

              // Index 2: Quick Action Placeholder
              const SizedBox.shrink(),

              // Index 3: Business Tab
              BusinessScreenBody(onOpenDrawer: _openDrawer),

              // Index 4: Account Tab
              AccountScreenBody(onOpenDrawer: _openDrawer),
            ],
          ),
        ),

        // Custom Bottom Navigation Bar
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: dashboardProvider.currentIndex == 2 ? 0 : dashboardProvider.currentIndex,
          onTap: (index) {
            if (index == 2) {
              // Center (settings) button: account security.
              Navigator.pushNamed(context, Routes.securityScreen);
              return;
            }
            dashboardProvider.setBottomNavIndex(index);
          },
        ),
      ),
    );
  }
}
