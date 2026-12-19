import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../../dashboard/model/supplier_dashboard_model.dart';

/// State of the supplier Wallet screen: the balances and payable totals
/// from the wallet, with the statement's entries merged in.
class SupplierWalletController extends ChangeNotifier {
  /// Null when neither the wallet nor the statement could be loaded.
  SupplierWalletModel? wallet;
  bool isLoading = false;

  int _request = 0;
  bool _disposed = false;

  /// Loads the wallet, then the statement, and merges them: the wallet's
  /// balances and totals (the statement's when the wallet failed) with the
  /// statement's entries (the wallet's when the statement has none or
  /// failed). Either request may fail on its own. A pull to refresh passes
  /// [showLoader] false so the current wallet stays until the new one
  /// arrives.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      _notify();
    }
    SupplierWalletModel? result;
    try {
      result = await fetchWallet();
    } catch (_) {}

    try {
      final statement = await fetchStatement();
      result = SupplierWalletModel(
        balances: result?.balances ?? statement.balances,
        payables: result?.payables ?? statement.payables,
        recentEntries: statement.recentEntries.isNotEmpty ? statement.recentEntries : result?.recentEntries ?? const [],
      );
    } catch (_) {}

    if (request != _request) return;
    wallet = result;
    isLoading = false;
    _notify();
  }

  /// The wallet through the Rx (`GET /supplier/wallet`).
  @protected
  Future<SupplierWalletModel> fetchWallet() => supplierWalletRxObj.fetchWallet();

  /// The statement through the Rx (`GET /supplier/wallet/transactions`).
  @protected
  Future<SupplierWalletModel> fetchStatement() => supplierWalletRxObj.fetchStatement();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
