import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_offer_model.dart';

enum SupplierOfferFilter { all, active, inactive }

/// State of My products: the paged offers with the search text and the
/// active/inactive filter applied on the device. Owns the search box's
/// text, which reaches [search] once typing pauses.
class SupplierOffersController extends ChangeNotifier {
  /// The search box's text; [onSearchChanged] applies it after a pause.
  final TextEditingController searchController = TextEditingController();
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
  Timer? _searchDebounce;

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
      final page = await fetchPage(1);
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
      final page = await fetchPage(_page + 1);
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

  /// What the search box types: applies [value] once typing pauses for
  /// 250 ms (each keystroke restarts the wait).
  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () => setSearch(value));
  }

  /// The search box's clear button: drops any search still waiting and
  /// shows every offer at once.
  void clearSearch() {
    _searchDebounce?.cancel();
    setSearch('');
  }

  void setFilter(SupplierOfferFilter value) {
    if (filter == value) return;
    filter = value;
    _notify();
  }

  /// One page of offers through the Rx (`GET /supplier/offers?page=`).
  @protected
  Future<SupplierOfferPageModel> fetchPage(int page) => supplierOfferRxObj.fetchOffers(page: page);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}

/// State of the offer detail screen: the one offer it shows.
class SupplierOfferDetailController extends ChangeNotifier {
  final String offerId;

  SupplierOfferModel? offer;
  String? error;
  bool isLoading = false;
  bool _disposed = false;

  SupplierOfferDetailController(this.offerId);

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      offer = await fetchOffer();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  /// The offer through the Rx (`GET /supplier/offers/{offer}`).
  @protected
  Future<SupplierOfferModel> fetchOffer() => supplierOfferRxObj.fetchOffer(offerId);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
