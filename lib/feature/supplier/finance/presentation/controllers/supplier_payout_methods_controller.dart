import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_withdrawal_model.dart';

/// State of the Payout methods screen: the saved payout methods, read from
/// the withdrawal options.
class SupplierPayoutMethodsController extends ChangeNotifier {
  SupplierWithdrawalOptionsModel options = const SupplierWithdrawalOptionsModel();

  /// Why the last load failed; null when it succeeded.
  String? error;
  bool isLoading = false;

  int _request = 0;
  bool _disposed = false;

  /// Loads the methods. A pull to refresh passes [showLoader] false so the
  /// current methods (or error) stay until the new result arrives.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      error = null;
      _notify();
    }
    try {
      final result = await fetchOptions();
      if (request == _request) {
        options = result;
        error = null;
      }
    } catch (e) {
      debugPrint('Supplier payout methods request failed: $e');
      if (request == _request) error = e.toString();
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// The options through the Rx (`GET /supplier/withdrawals/options`).
  @protected
  Future<SupplierWithdrawalOptionsModel> fetchOptions() => supplierWithdrawalRxObj.fetchOptions();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
