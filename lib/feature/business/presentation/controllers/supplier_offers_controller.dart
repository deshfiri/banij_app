import 'package:flutter/foundation.dart';

import '../../data/supplier_dashboard_api.dart';
import '../../model/supplier_offer_model.dart';

enum SupplierOfferFilter { all, active, inactive }

class SupplierOffersController extends ChangeNotifier {
  final SupplierDashboardApi api;

  SupplierOffersController({SupplierDashboardApi? api})
    : api = api ?? SupplierDashboardApi.instance;

  List<SupplierOfferModel> offers = const [];
  String search = '';
  SupplierOfferFilter filter = SupplierOfferFilter.all;
  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;
  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;
  bool _disposed = false;

  bool get hasMore => _hasMore;

  List<SupplierOfferModel> get visibleOffers => offers.where((offer) {
    final matchesFilter = switch (filter) {
      SupplierOfferFilter.all => true,
      SupplierOfferFilter.active => offer.status.toLowerCase() == 'active',
      SupplierOfferFilter.inactive => offer.status.toLowerCase() != 'active',
    };
    return matchesFilter && offer.matches(search);
  }).toList(growable: false);

  Future<void> refresh() async {
    final request = ++_requestId;
    isLoading = true;
    error = null;
    _notify();
    try {
      final page = await api.fetchOffers(page: 1);
      if (request != _requestId) return;
      offers = page.offers;
      _page = page.currentPage ?? 1;
      _hasMore = page.hasMore;
    } catch (e) {
      if (request == _requestId) error = e.toString();
    } finally {
      if (request == _requestId) {
        isLoading = false;
        _notify();
      }
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore || isLoading) return;
    final request = _requestId;
    isLoadingMore = true;
    error = null;
    _notify();
    try {
      final page = await api.fetchOffers(page: _page + 1);
      if (request != _requestId) return;
      offers = [...offers, ...page.offers];
      _page = page.currentPage ?? _page + 1;
      _hasMore = page.hasMore;
    } catch (e) {
      if (request == _requestId) error = e.toString();
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  void setSearch(String value) {
    final next = value.trim();
    if (next == search) return;
    search = next;
    _notify();
  }

  void setFilter(SupplierOfferFilter value) {
    if (filter == value) return;
    filter = value;
    _notify();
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

class SupplierOfferDetailController extends ChangeNotifier {
  final String offerId;
  final SupplierDashboardApi api;

  SupplierOfferModel? offer;
  String? error;
  bool isLoading = false;
  bool _disposed = false;

  SupplierOfferDetailController(
    this.offerId, {
    SupplierDashboardApi? api,
  }) : api = api ?? SupplierDashboardApi.instance;

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      offer = await api.fetchOffer(offerId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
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
