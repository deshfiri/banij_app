import 'package:flutter/foundation.dart';

import '../../../../helpers/error_message.dart';
import '../../data/kyc_api.dart';
import '../../model/kyc_detail_model.dart';

/// State of the Application & KYC details screen: the KYC round with its
/// status, reviewer feedback and documents.
class SupplierKycController extends ChangeNotifier {
  KycDetailModel? detail;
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
      final result = await fetchDetail();
      if (request == _request) detail = result;
    } catch (e) {
      debugPrint('KYC details request failed: $e');
      if (request == _request) {
        final message = e.apiErrorMessage;
        error = message.contains('DioException') || message.contains('Failure') ? '' : message;
      }
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// `GET /kyc`.
  @protected
  Future<KycDetailModel> fetchDetail() => KycApi.instance.fetchDetail();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
