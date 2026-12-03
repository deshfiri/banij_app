import 'package:flutter/foundation.dart';

import '../../data/supplier_dashboard_api.dart';
import '../../model/supplier_stock_model.dart';

class SupplierStockController extends ChangeNotifier {
  final SupplierDashboardApi api;

  SupplierStockController({SupplierDashboardApi? api})
    : api = api ?? SupplierDashboardApi.instance;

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
      final result = await api.fetchStockOffers();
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
      await api.submitStockUpdate(
        offerId: offerId,
        quantity: quantity,
        note: note,
      );
      await refresh();
    } finally {
      submittingOfferIds.remove(offerId);
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
