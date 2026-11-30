import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dashboard_provider.dart';
import 'all_routes.dart';

/// Back to the dashboard on one of its bottom-bar tabs.
abstract final class HomeNavigation {
  static const int homeTab = 0;
  static const int accountTab = 4;

  /// Selects the Home tab and returns to the dashboard below this screen
  /// (keeping its state). If the dashboard is not in the stack, opens it
  /// as the only screen.
  static void goToDashboardHome(BuildContext context) => goToDashboardTab(context, homeTab);

  /// The avatar in a pushed screen's header: the dashboard's Account tab.
  static void goToAccountTab(BuildContext context) => goToDashboardTab(context, accountTab);

  /// Selects bottom-bar tab [index] and returns to the dashboard below this
  /// screen, or opens it as the only screen when it is not in the stack.
  static void goToDashboardTab(BuildContext context, int index) {
    try {
      context.read<DashboardProvider>().setBottomNavIndex(index);
    } on ProviderNotFoundException {
      // Not registered (tests): the dashboard opens on Home anyway.
    }
    final navigator = Navigator.of(context);
    var reachedDashboard = false;
    navigator.popUntil((route) {
      if (route.settings.name == Routes.dashboardScreen) {
        reachedDashboard = true;
        return true;
      }
      return route.isFirst;
    });
    if (!reachedDashboard) {
      navigator.pushNamedAndRemoveUntil(Routes.dashboardScreen, (route) => false);
    }
  }
}
