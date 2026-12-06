import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/partner_website_models.dart';

/// Where a catalogue product stands for this website.
enum ChooseState { idle, adding, added, alreadySelected }

/// State of the Choose products screen: the dropshipping catalogue (search,
/// pages) and adding products to one website. [added] collects the new
/// selections for the products list.
class ChooseProductsController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  ChooseProductsController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance;

  List<DropshippingProduct> products = const [];
  final List<WebsiteProduct> added = [];
  final Map<String, ChooseState> _states = {};
  String search = '';
  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;
  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;
  bool _disposed = false;
  Timer? _searchDebounce;

  bool get hasMore => _hasMore;
  ChooseState stateOf(String slug) => _states[slug] ?? ChooseState.idle;

  Future<void> refresh() async {
    final request = ++_requestId;
    isLoading = true;
    error = null;
    _notify();
    try {
      final page = await _rx.dropshipping(search: search);
      if (request != _requestId) return;
      products = page.products;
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
      final page = await _rx.dropshipping(search: search, page: _page + 1);
      if (request != _requestId) return;
      products = [...products, ...page.products];
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } catch (_) {
      // Scrolling again retries.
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

  /// Reads the product's detail (its `public_id`, and whether this website
  /// already sells it), then selects it. Null on success or a message.
  Future<String?> add(DropshippingProduct product) async {
    if (stateOf(product.slug) != ChooseState.idle) return null;
    _states[product.slug] = ChooseState.adding;
    _notify();
    try {
      final detail = await _rx.dropshippingDetail(product.slug);
      if (detail.selectedOnWebsite[websiteId] == true) {
        _states[product.slug] = ChooseState.alreadySelected;
        return null;
      }
      if (!detail.canPublish || detail.publicId.isEmpty) {
        _states[product.slug] = ChooseState.idle;
        return 'This product cannot be sold on your website.';
      }
      added.add(await _rx.selectProduct(websiteId, detail.publicId));
      _states[product.slug] = ChooseState.added;
      return null;
    } catch (e) {
      _states[product.slug] = ChooseState.idle;
      return e.toString();
    } finally {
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
    super.dispose();
  }
}
