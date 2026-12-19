import 'package:flutter/material.dart';

import '../feature/partner/business/model/referrals_model.dart';
import '../feature/supplier/dashboard/model/supplier_dashboard_model.dart';
import '../feature/shared/kyc/model/verification_history_model.dart';
import '../helpers/error_message.dart';
import '../networks/api_access.dart';

class SupplierDashboardProvider extends ChangeNotifier {
  String _activeDrawerItem = 'Application & KYC';
  int _currentIndex = 0;

  SupplierDashboardData? _data;
  bool _isLoading = false;
  String? _error;

  VerificationHistoryResponseModel? _verificationHistoryModel;
  bool _isLoadingHistory = false;
  String? _historyError;

  ReferralsModel? _referralsModel;
  bool _isLoadingReferrals = false;
  String? _referralsError;

  String get activeDrawerItem => _activeDrawerItem;
  int get currentIndex => _currentIndex;

  /// The dashboard summary with the profile, wallet and stock; null until
  /// the first load ends.
  SupplierDashboardData? get data => _data;
  bool get isLoading => _isLoading;

  /// Why the last load failed (`GET /supplier/dashboard`); null otherwise.
  String? get error => _error;

  VerificationHistoryResponseModel? get verificationHistoryModel => _verificationHistoryModel;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get historyError => _historyError;

  ReferralsModel? get referralsModel => _referralsModel;
  bool get isLoadingReferrals => _isLoadingReferrals;
  String? get referralsError => _referralsError;

  void setActiveDrawerItem(String item) {
    _activeDrawerItem = item;
    notifyListeners();
  }

  void setBottomNavIndex(int index) {
    if (index == 2) return; // Quick Action (+) button handled separately
    _currentIndex = index;
    notifyListeners();
  }

  /// Loads the dashboard.
  Future<void> load({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh) _data = null;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _data = await supplierDashboardRxObj.fetchDashboard();
    } catch (e) {
      _error = e.readableApiError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchVerificationHistory({bool refresh = false}) async {
    if (_isLoadingHistory) return;
    if (!refresh && _verificationHistoryModel == null) _isLoadingHistory = true;
    _historyError = null;
    notifyListeners();
    try {
      _verificationHistoryModel = await verificationHistoryRxObj.fetchVerificationHistory();
    } catch (e) {
      _historyError = e.readableApiError;
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  Future<void> fetchPartnerNetwork({bool refresh = false}) async {
    if (_isLoadingReferrals) return;
    if (!refresh && _referralsModel == null) _isLoadingReferrals = true;
    _referralsError = null;
    notifyListeners();
    try {
      _referralsModel = await referralsRxObj.fetchReferrals();
    } catch (e) {
      _referralsError = e.readableApiError;
    } finally {
      _isLoadingReferrals = false;
      notifyListeners();
    }
  }
}
