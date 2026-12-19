import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/hero_page_header.dart';
import '../../../../../../common_widget/hero_shell.dart';
import '../../../../../../constants/app_constants.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/all_routes.dart';
import '../../../../../../helpers/di.dart';
import '../../../../../../providers/notification_provider.dart';
import '../../../../../../providers/supplier_dashboard_provider.dart';
import '../../../../../shared/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';
import 'supplier_dashboard_content.dart';
import 'supplier_dashboard_hero.dart';

/// Supplier dashboard home (bottom-nav index 0), laid out like the user
/// dashboard: [SupplierDashboardHero] over [SupplierDashboardContent].
/// This widget only wires them to the providers and routes; it loads the
/// dashboard on first show and on pull-to-refresh.
class SupplierHomeTab extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenAccount;

  const SupplierHomeTab({
    super.key,
    required this.onOpenDrawer,
    required this.onOpenAccount,
  });

  @override
  State<SupplierHomeTab> createState() => _SupplierHomeTabState();
}

class _SupplierHomeTabState extends State<SupplierHomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SupplierDashboardProvider>().load();
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  Future<void> _refresh() => Future.wait([
    context.read<SupplierDashboardProvider>().load(refresh: true),
    context.read<NotificationProvider>().fetchNotifications(),
  ]);

  void _open(String route) => Navigator.pushNamed(context, route);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SupplierDashboardProvider>();
    final unreadCount = context.select<NotificationProvider, int>(
      (p) => p.unreadCount,
    );
    final data = provider.data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SupplierDashboardHero(
          summary: data?.summary,
          counts: data?.counts,
          profile: data?.profile,
          fallbackName: appData.read(KkName)?.toString() ?? '',
          unreadCount: unreadCount,
          onMenu: widget.onOpenDrawer,
          onNotifications: () => _open(Routes.notificationScreen),
          onProfile: widget.onOpenAccount,
        ),
        Expanded(
          child: RefreshIndicator(
            color: primaryOrange,
            backgroundColor: AppColorsTheme.cardBg(context),
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              // The hero's sheet corners curve down into the top padding,
              // as on the partner home; the end clears the floating bar.
              padding: EdgeInsets.fromLTRB(
                20.w,
                HeroSurface.sheetRadius * heroScale(context) + 8.h,
                20.w,
                24.h + CustomBottomNavBar.contentClearance(context),
              ),
              child: SupplierDashboardContent(
                data: data,
                isLoading: provider.isLoading,
                error: provider.error,
                onRetry: () => provider.load(refresh: true),
                onOpenApplication: () => _open(Routes.kycVerificationScreen),
                onOpenHistory: () => _open(Routes.verificationHistoryScreen),
                onOpenAccount: widget.onOpenAccount,
                onOpenOperations: () => provider.setBottomNavIndex(3),
                onOpenFinance: () => provider.setBottomNavIndex(1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
