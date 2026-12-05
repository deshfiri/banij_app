import 'package:flutter/foundation.dart';

import '../../../../helpers/error_message.dart';
import '../../../../networks/api_access.dart';
import '../../model/supplier_fulfilment_model.dart';

/// State of the Fulfilment screen: the paged commitments and the moves in
/// flight.
class SupplierFulfilmentController extends ChangeNotifier {
  List<SupplierFulfilmentModel> items = const [];

  /// Every commitment (`meta.total`); null until known.
  int? total;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = false;
  bool loadMoreFailed = false;

  /// Why the last first-page load failed; empty when there is no readable
  /// reason.
  String? error;

  /// Commitments with a move being sent (their buttons show a spinner).
  final Set<String> busyIds = {};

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
      debugPrint('Supplier fulfilment request failed: $e');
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
      debugPrint('Loading more supplier fulfilment failed: $e');
      if (request == _request) loadMoreFailed = true;
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  /// Sends [action] for [commitment]; the updated commitment then replaces
  /// it in the list. Throws (with the server's reason) when the move is
  /// refused.
  Future<void> advance(
    SupplierFulfilmentModel commitment,
    String action, {
    String? reason,
    DateTime? expectedReadyAt,
  }) async {
    if (commitment.id.isEmpty || busyIds.contains(commitment.id)) return;
    busyIds.add(commitment.id);
    _notify();
    try {
      final updated = await sendAdvance(commitment.id, action, reason: reason, expectedReadyAt: expectedReadyAt);
      if (updated.id.isEmpty) {
        // No commitment in the answer: reload to show where it stands.
        await refresh(showLoader: false);
      } else {
        items = [for (final item in items) item.id == commitment.id ? updated : item];
      }
    } finally {
      busyIds.remove(commitment.id);
      _notify();
    }
  }

  /// One page through the Rx (`GET /supplier/fulfilment?page=`).
  @protected
  Future<SupplierFulfilmentPageModel> fetchPage(int page) => supplierFulfilmentRxObj.fetchFulfilment(page: page);

  /// `POST /supplier/fulfilment/{commitment}/advance` through the Rx.
  @protected
  Future<SupplierFulfilmentModel> sendAdvance(
    String commitment,
    String action, {
    String? reason,
    DateTime? expectedReadyAt,
  }) =>
      supplierFulfilmentRxObj.advance(commitment, action: action, reason: reason, expectedReadyAt: expectedReadyAt);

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
