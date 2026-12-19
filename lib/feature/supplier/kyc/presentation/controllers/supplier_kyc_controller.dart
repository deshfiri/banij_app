import 'package:flutter/foundation.dart';

import '../../../../../helpers/error_message.dart';
import '../../../../../networks/api_access.dart';
import '../../model/supplier_kyc_model.dart';

/// State of the Application & KYC screen: the supplier's KYC round with its
/// status, reviewer feedback and documents, what is still asked, and
/// earlier rounds (`GET /supplier/kyc`).
class SupplierKycController extends ChangeNotifier {
  SupplierKycData? kyc;
  bool isLoading = false;

  /// Why the last load failed; empty when there is no readable reason.
  String? error;

  int _request = 0;
  bool _disposed = false;

  /// Loads the round. What is shown stays on screen until the new one
  /// arrives (pull to refresh).
  Future<void> refresh() async {
    final request = ++_request;
    isLoading = true;
    error = null;
    _notify();
    try {
      final result = await fetchKyc();
      if (request == _request) kyc = result;
    } catch (e) {
      debugPrint('Supplier KYC request failed: $e');
      if (request == _request) error = e.readableApiError;
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// The round through the Rx (`GET /supplier/kyc`).
  @protected
  Future<SupplierKycData> fetchKyc() => supplierKycRxObj.fetchKyc();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
