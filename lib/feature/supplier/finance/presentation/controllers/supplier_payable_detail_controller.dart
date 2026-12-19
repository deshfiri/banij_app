import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_payable_model.dart';

/// State of the payable detail screen: the one payable it shows.
class SupplierPayableDetailController extends ChangeNotifier {
  final String payableId;

  SupplierPayableModel? payable;

  /// Why the last load failed; null when it succeeded.
  String? error;
  bool isLoading = false;

  int _request = 0;
  bool _disposed = false;

  SupplierPayableDetailController(this.payableId);

  /// Loads the payable. What is shown stays on screen until the new one
  /// arrives; a pull to refresh passes [showLoader] false so a shown error
  /// stays too.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      error = null;
      _notify();
    }
    try {
      final result = await fetchPayable();
      if (request == _request) {
        payable = result;
        error = null;
      }
    } catch (e) {
      debugPrint('Supplier payable detail request failed: $e');
      if (request == _request) error = e.toString();
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// The payable through the Rx (`GET /supplier/payables/{payable}`).
  @protected
  Future<SupplierPayableModel> fetchPayable() => supplierPayableRxObj.fetchPayable(payableId);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
