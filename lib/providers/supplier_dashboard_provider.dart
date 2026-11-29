import 'package:flutter/material.dart';

import '../feature/business/model/supplier_dashboard_model.dart';
import '../helpers/error_message.dart';
import '../networks/api_access.dart';

class SupplierDashboardProvider extends ChangeNotifier {
  String _activeDrawerItem = 'Application & KYC';
  int _currentIndex = 0;

  SupplierDashboardData? _data;
  bool _isLoading = false;
  String? _error;

  String get activeDrawerItem => _activeDrawerItem;
  int get currentIndex => _currentIndex;

  /// Profile, wallet and activity totals; null until the first load ends.
  SupplierDashboardData? get data => _data;
  bool get isLoading => _isLoading;

  /// Why the last load failed (the profile request); null otherwise. Empty
  /// when the server gave no readable reason.
  String? get error => _error;

  void setActiveDrawerItem(String item) {
    _activeDrawerItem = item;
    notifyListeners();
  }

  void setBottomNavIndex(int index) {
    if (index == 2) return; // Quick Action (+) button handled separately
    _currentIndex = index;
    notifyListeners();
  }

  /// Loads the dashboard. A first load clears what is shown, so a previous
  /// account's figures never appear after signing in again (the provider
  /// lives for the whole app); a [refresh] keeps them on screen until the
  /// new ones arrive.
  Future<void> load({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh) _data = null;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _data = await supplierDashboardRxObj.fetchDashboard();
    } catch (e) {
      final message = e.apiErrorMessage;
      _error = message.contains('DioException') || message.contains('Failure') ? '' : message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
