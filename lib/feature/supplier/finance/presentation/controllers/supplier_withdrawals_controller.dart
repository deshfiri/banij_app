import 'package:flutter/widgets.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_withdrawal_model.dart';

/// State of the Withdrawals screen: the supplier's withdrawal requests with
/// the search text applied on the device, and the withdrawal options the
/// request sheet opens with.
class SupplierWithdrawalsController extends ChangeNotifier {
  List<SupplierWithdrawalModel> withdrawals = const [];

  /// The search box's text; [search] follows it through [setSearch].
  final TextEditingController searchController = TextEditingController();

  /// The search text as typed.
  String search = '';
  bool isLoading = false;

  /// Balance, limits and payout methods for the request sheet.
  SupplierWithdrawalOptionsModel options = const SupplierWithdrawalOptionsModel();
  bool isLoadingOptions = false;

  int _request = 0;
  bool _disposed = false;

  /// The withdrawals that match [search].
  List<SupplierWithdrawalModel> get visibleWithdrawals =>
      withdrawals.where((item) => item.matches(search)).toList(growable: false);

  /// Loads the withdrawals; a failure empties the list. A pull to refresh
  /// (and the refresh after a request) passes [showLoader] false so the
  /// current rows stay until the new ones arrive.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      _notify();
    }
    try {
      final result = await fetchWithdrawals();
      if (request == _request) withdrawals = result;
    } catch (_) {
      if (request == _request) withdrawals = const [];
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// Loads the options before the request sheet opens; a failure leaves
  /// the empty options. Each sheet opens with what the latest load left,
  /// so no response is dropped here.
  Future<void> loadOptions() async {
    isLoadingOptions = true;
    _notify();
    try {
      options = await fetchOptions();
    } catch (_) {
      options = const SupplierWithdrawalOptionsModel();
    } finally {
      isLoadingOptions = false;
      _notify();
    }
  }

  void setSearch(String value) {
    if (value == search) return;
    search = value;
    _notify();
  }

  /// The withdrawals through the Rx (`GET /supplier/withdrawals`).
  @protected
  Future<List<SupplierWithdrawalModel>> fetchWithdrawals() => supplierWithdrawalRxObj.fetchWithdrawals();

  /// The options through the Rx (`GET /supplier/withdrawals/options`).
  @protected
  Future<SupplierWithdrawalOptionsModel> fetchOptions() => supplierWithdrawalRxObj.fetchOptions();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    searchController.dispose();
    super.dispose();
  }
}
