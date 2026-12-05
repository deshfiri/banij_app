import 'package:flutter/foundation.dart';

import '../../../../helpers/error_message.dart';
import '../../../../networks/api_access.dart';
import '../../model/supplier_allocation_model.dart';

/// State of the Allocated orders screen: the paged allocated order lines.
class SupplierAllocationsController extends ChangeNotifier {
  List<SupplierAllocationModel> items = const [];

  /// Every allocated line (`meta.total`); null until known.
  int? total;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = false;
  bool loadMoreFailed = false;

  /// Why the last first-page load failed; empty when there is no readable
  /// reason.
  String? error;

  int _page = 1;
  int _request = 0;
  bool _disposed = false;

  /// Loads the first page. A pull to refresh passes [showLoader] false so
  /// the current rows stay until the new ones arrive.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) isLoading = true;
    error = null;
    _notify();
    try {
      final page = await fetchPage(1);
      if (request != _request) return;
      items = page.items;
      total = page.total;
      hasMore = page.hasMore;
      _page = page.currentPage;
      loadMoreFailed = false;
    } catch (e) {
      debugPrint('Supplier allocations request failed: $e');
      if (request == _request) error = _readable(e);
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    final request = _request;
    isLoadingMore = true;
    loadMoreFailed = false;
    _notify();
    try {
      final next = await fetchPage(_page + 1);
      if (request != _request) return;
      items = [...items, ...next.items];
      total = next.total ?? total;
      hasMore = next.hasMore;
      _page = next.currentPage;
    } catch (e) {
      debugPrint('Loading more supplier allocations failed: $e');
      if (request == _request) loadMoreFailed = true;
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  /// One page through the Rx (`GET /supplier/allocations?page=`).
  @protected
  Future<SupplierAllocationPageModel> fetchPage(int page) => supplierAllocationRxObj.fetchAllocations(page: page);

  static String _readable(Object error) {
    final message = error.apiErrorMessage;
    return message.contains('DioException') || message.contains('Failure') ? '' : message;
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
