import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../partner_website/model/partner_website_models.dart' show FilterOption;
import '../../data/customer_api.dart';
import '../../data/customer_rx.dart';
import '../../model/customer_models.dart';

/// State of the partner's customer list: pages (25 each, most recent order
/// first), search, and the audience, source and store filters. Owns the
/// search box's text, which reaches [search] once typing pauses.
class CustomersController extends ChangeNotifier {
  final CustomerApi api;

  /// Requests go through the Rx over [api] (`customerRxObj` for the app's).
  late final CustomerRx _rx = CustomerRx.of(api);

  CustomersController({CustomerApi? api}) : api = api ?? CustomerApi.instance;

  /// The search box's text; [onSearchChanged] applies it after a pause.
  final TextEditingController searchController = TextEditingController();
  List<CustomerSummary> customers = const [];

  /// The stores to filter by, as the API names them.
  List<FilterOption> stores = const [];
  int? total;
  String search = '';

  /// [CustomerSource.website], [CustomerSource.external] or null for both.
  String? source;

  /// A value from [stores]; null for every store.
  String? store;

  /// One of [CustomerAudience.values].
  String audience = CustomerAudience.registered;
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
  bool get isFiltered =>
      search.isNotEmpty || source != null || store != null || audience != CustomerAudience.registered;

  /// The chosen store's name; null for every store.
  String? get storeLabel => stores.where((s) => s.value == store).firstOrNull?.label;

  /// Reloads the first page with the current filters.
  Future<void> refresh() async {
    final request = ++_requestId;
    isLoading = true;
    error = null;
    _notify();
    try {
      final page = await _rx.fetchCustomers(search: search, source: source, store: store, audience: audience);
      if (request != _requestId) return; // a newer filter replaced this one
      customers = page.customers;
      if (page.stores.isNotEmpty) stores = page.stores;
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
      final page = await _rx.fetchCustomers(
        page: _page + 1,
        search: search,
        source: source,
        store: store,
        audience: audience,
      );
      if (request != _requestId) return;
      final known = {for (final c in customers) _key(c)};
      customers = [...customers, ...page.customers.where((c) => !known.contains(_key(c)))];
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } catch (_) {
      // Keep what is shown; scrolling again retries.
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  /// A row's identity: the same id can appear once per source.
  static String _key(CustomerSummary c) => '${c.kind}/${c.id}';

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
  /// shows every customer at once.
  void clearSearch() {
    _searchDebounce?.cancel();
    setSearch('');
  }

  void setAudience(String value) {
    if (value == audience) return;
    audience = value;
    refresh();
  }

  /// Picks [value]; picking the chosen source again shows both.
  void toggleSource(String value) {
    source = source == value ? null : value;
    refresh();
  }

  void setStore(String? value) {
    if (value == store) return;
    store = value;
    refresh();
  }

  /// Empties the search box (always) and puts every filter back to its
  /// default, reloading only when one was set.
  void clearFilters() {
    _searchDebounce?.cancel();
    searchController.clear();
    if (!isFiltered) return;
    search = '';
    source = null;
    store = null;
    audience = CustomerAudience.registered;
    refresh();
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
