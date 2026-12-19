import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/partner_website_models.dart';

/// State of a website's product list: pages, filters, the publishing
/// allowance, and per-row actions (publish, edit, remove). Actions return
/// null on success or a message to show. Owns the search box's text, which
/// reaches [search] once typing pauses.
class WebsiteProductsController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  WebsiteProductsController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance;

  /// The search box's text; [onSearchChanged] applies it after a pause.
  final TextEditingController searchController = TextEditingController();
  List<WebsiteProduct> products = const [];
  PublishingAllowance publishing = const PublishingAllowance();
  List<FilterOption> statuses = const [];
  List<WebsiteCategory>? categories;
  String search = '';
  String? status;
  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;
  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;
  final Set<String> _busy = {};
  bool _disposed = false;
  Timer? _searchDebounce;

  bool get hasMore => _hasMore;
  bool isBusy(String selectionId) => _busy.contains(selectionId);

  /// Reloads the first page with the current filters.
  Future<void> refresh() async {
    final request = ++_requestId;
    isLoading = true;
    error = null;
    _notify();
    try {
      final page = await _rx.products(websiteId, search: search, status: status);
      if (request != _requestId) return; // a newer search replaced this one
      products = page.products;
      publishing = page.publishing;
      if (page.statuses.isNotEmpty) statuses = page.statuses;
      _page = page.currentPage;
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
    _notify();
    try {
      final page = await _rx.products(websiteId, search: search, status: status, page: _page + 1);
      if (request != _requestId) return;
      products = [...products, ...page.products];
      publishing = page.publishing;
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

  void setStatus(String? value) {
    if (value == status) return;
    status = value;
    refresh();
  }

  /// Puts the product on sale or takes it off.
  Future<String?> togglePublished(WebsiteProduct product) async {
    final publish = !product.isPublished;
    if (publish && publishing.isFull) return 'Your package\'s limit on products on sale is reached.';
    return _run(product.id, () async {
      final updated = await _rx.setPublished(websiteId, product.id, published: publish);
      _replace(updated);
      if (updated.isPublished != product.isPublished) _adjustPublished(updated.isPublished ? 1 : -1);
    });
  }

  /// Saves only [changes] (the keys the person edited).
  Future<String?> update(WebsiteProduct product, Map<String, dynamic> changes) =>
      _run(product.id, () async => _replace(await _rx.updateProduct(websiteId, product.id, changes)));

  /// Stops selling it on this website.
  Future<String?> remove(WebsiteProduct product) => _run(product.id, () async {
        await _rx.removeProduct(websiteId, product.id);
        products = products.where((p) => p.id != product.id).toList();
        if (product.isPublished) _adjustPublished(-1);
      });

  /// Adds a selection made on the Choose products screen to the top.
  void addSelection(WebsiteProduct product) {
    if (products.any((p) => p.id == product.id)) return;
    products = [product, ...products];
    _notify();
  }

  /// The website's categories, for the edit form (loaded once).
  Future<List<WebsiteCategory>> loadCategories({bool force = false}) async {
    if (categories != null && !force) return categories!;
    try {
      categories = await _rx.categories(websiteId);
    } catch (_) {
      categories ??= const [];
    }
    _notify();
    return categories!;
  }

  void _replace(WebsiteProduct updated) {
    products = [for (final p in products) p.id == updated.id ? updated : p];
  }

  /// Keeps "X of Y published" current after a publish / unpublish / remove
  /// (a count, not money).
  void _adjustPublished(int delta) {
    final used = (publishing.used + delta).clamp(0, 1 << 30);
    final limit = publishing.limit;
    publishing = PublishingAllowance(limit: limit, used: used, remaining: limit == null ? null : (limit - used).clamp(0, limit));
  }

  Future<String?> _run(String key, Future<void> Function() action) async {
    if (_busy.contains(key)) return null;
    _busy.add(key);
    _notify();
    try {
      await action();
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _busy.remove(key);
      _notify();
    }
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
