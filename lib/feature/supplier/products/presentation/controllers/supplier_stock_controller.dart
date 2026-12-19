import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_stock_model.dart';

/// State of the Stock screen: every offer's stock and which offers have an
/// update being sent.
class SupplierStockController extends ChangeNotifier {
  List<SupplierStockOfferModel> offers = const [];
  final Set<String> submittingOfferIds = {};
  bool isLoading = false;
  String? error;
  int _requestId = 0;
  bool _disposed = false;

  Future<void> refresh() async {
    final request = ++_requestId;
    isLoading = true;
    error = null;
    _notify();
    try {
      final result = await fetchOffers();
      if (request == _requestId) offers = result;
    } catch (e) {
      if (request == _requestId) error = e.toString();
    } finally {
      if (request == _requestId) {
        isLoading = false;
        _notify();
      }
    }
  }

  Future<void> submitUpdate({
    required String offerId,
    required int quantity,
    String? note,
  }) async {
    if (submittingOfferIds.contains(offerId)) return;
    submittingOfferIds.add(offerId);
    _notify();
    try {
      await sendUpdate(offerId: offerId, quantity: quantity, note: note);
      await refresh();
    } finally {
      submittingOfferIds.remove(offerId);
      _notify();
    }
  }

  /// Every offer's stock through the Rx (`GET /supplier/stock`).
  @protected
  Future<List<SupplierStockOfferModel>> fetchOffers() => supplierStockRxObj.fetchStockOffers();

  /// `POST /supplier/offers/{offer}/stock-updates` through the Rx.
  @protected
  Future<void> sendUpdate({required String offerId, required int quantity, String? note}) =>
      supplierStockRxObj.submitStockUpdate(offerId: offerId, quantity: quantity, note: note);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
