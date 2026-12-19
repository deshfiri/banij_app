import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/partner_website_models.dart' show FilterOption;
import '../../model/website_order_models.dart';

/// State of a website's order list: pages (20 each, newest first), search,
/// the status filter, and the statuses the API offers. Owns the search
/// box's text, which reaches [search] once typing pauses.
class WebsiteOrdersController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  WebsiteOrdersController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance;

  /// The search box's text; [onSearchChanged] applies it after a pause.
  final TextEditingController searchController = TextEditingController();
  List<WebsiteOrderSummary> orders = const [];
  List<FilterOption> statuses = const [];
  String? websiteName;
  int? total;
  String search = '';
  String? status;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasLoaded = false;
  String? error;
  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;
  bool _disposed = false;
  Timer? _searchDebounce;

  bool get hasMore => _hasMore;
  bool get isFiltered => search.isNotEmpty || status != null;

  /// Reloads the first page with the current filters.
  Future<void> refresh() async {
    final request = ++_requestId;
    isLoading = true;
    error = null;
    _notify();
    try {
      final page = await _rx.orders(websiteId, search: search, status: status);
      if (request != _requestId) return; // a newer search replaced this one
      orders = page.orders;
      if (page.statuses.isNotEmpty) statuses = page.statuses;
      websiteName = page.websiteName ?? websiteName;
      total = page.total;
      _page = page.currentPage;
      _hasMore = page.hasMore;
      hasLoaded = true;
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
    _notify();
    try {
      final page = await _rx.orders(websiteId, search: search, status: status, page: _page + 1);
      if (request != _requestId) return;
      final known = {for (final o in orders) o.id};
      orders = [...orders, ...page.orders.where((o) => !known.contains(o.id))];
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } catch (_) {
      // Keep what is shown; scrolling again retries.
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  void setSearch(String value) {
    if (value.trim() == search) return;
    search = value.trim();
    refresh();
  }

  /// What the search box types: applies [value] once typing pauses for
  /// 400 ms (each keystroke restarts the wait).
  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () => setSearch(value));
  }

  /// The keyboard's search key: drops any search still waiting and applies
  /// [value] at once.
  void submitSearch(String value) {
    _searchDebounce?.cancel();
    setSearch(value);
  }

  /// The search box's clear button: drops any search still waiting and
  /// shows every order at once.
  void clearSearch() {
    _searchDebounce?.cancel();
    setSearch('');
  }

  void setStatus(String? value) {
    if (value == status) return;
    status = value;
    refresh();
  }

  /// Empties the search box (always) and drops the search and status
  /// filters, reloading only when one was set.
  void clearFilters() {
    _searchDebounce?.cancel();
    searchController.clear();
    if (!isFiltered) return;
    search = '';
    status = null;
    refresh();
  }

  /// Shows an order as its detail screen last saw it (after a cancel or a
  /// return) without reloading the list.
  void replace(WebsiteOrderSummary updated) {
    final index = orders.indexWhere((o) => o.id == updated.id);
    if (index < 0) return;
    orders = [...orders]..[index] = updated;
    _notify();
  }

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
