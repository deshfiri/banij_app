import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dashboard_provider.dart';
import 'all_routes.dart';

/// Back to the dashboard on its Home tab (bottom bar index 0).
abstract final class HomeNavigation {
  /// Selects the Home tab and returns to the dashboard below this screen
  /// (keeping its state). If the dashboard is not in the stack, opens it
  /// as the only screen.
  static void goToDashboardHome(BuildContext context) {
    try {
      context.read<DashboardProvider>().setBottomNavIndex(0);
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
