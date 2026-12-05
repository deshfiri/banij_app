import 'package:flutter/foundation.dart';

import '../../data/supplier_dashboard_api.dart';
import '../../model/supplier_dashboard_model.dart';
import '../../model/supplier_payable_model.dart';

/// State of the supplier Payables screen: the totals by stage (from the
/// wallet's `payable_totals`), the paged payables list and the stage it is
/// filtered to.
class SupplierPayablesController extends ChangeNotifier {
  final SupplierDashboardApi api;

  SupplierPayablesController({SupplierDashboardApi? api}) : api = api ?? SupplierDashboardApi.instance;

  /// The stages the total cards show and filter by, in settlement order.
  static const List<String> stages = ['pending', 'eligible', 'settled'];

  List<SupplierPayableModel> items = const [];

  /// Totals by stage; null until the first load succeeds.
  SupplierPayableTotals? totals;
  bool totalsLoading = false;

  /// Stage the list is filtered to; empty for all payables.
  String selectedStatus = '';
  String? error;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = false;
  bool loadMoreFailed = false;

  int _page = 1;
  int _listRequest = 0;
  int _totalsRequest = 0;
  bool _disposed = false;

  /// Loads the totals and the first page. A pull to refresh passes
  /// [showLoader] false so the current rows stay until the new ones arrive.
  Future<void> refresh({bool showLoader = true}) => Future.wait([
        loadTotals(),
        loadList(showLoader: showLoader),
      ]);

  /// Total of one stage ('pending', 'eligible' or 'settled').
  SupplierMoney? totalFor(String stage) => switch (stage) {
        'pending' => totals?.pending,
        'eligible' => totals?.eligible,
        'settled' => totals?.settled,
        _ => null,
      };

  /// Filters the list to [stage]; choosing the current stage again shows
  /// all payables.
  Future<void> toggleStatus(String stage) => loadList(status: selectedStatus == stage ? '' : stage);

  Future<void> loadTotals() async {
    final request = ++_totalsRequest;
    totalsLoading = true;
    _notify();
    try {
      final result = await fetchTotals();
      if (request == _totalsRequest) totals = result;
    } catch (e) {
      // Keeps the last totals; the cards show "—" when there are none.
      debugPrint('Supplier payable totals request failed: $e');
    } finally {
      if (request == _totalsRequest) {
        totalsLoading = false;
        _notify();
      }
    }
  }

  /// Loads the first page for [status] (the current filter when null). A
  /// new filter clears the rows so another stage's payables never show
  /// under it.
  Future<void> loadList({String? status, bool showLoader = true}) async {
    final request = ++_listRequest;
    if (status != null && status != selectedStatus) {
      selectedStatus = status;
      items = const [];
      hasMore = false;
    }
    if (showLoader) isLoading = true;
    error = null;
    _notify();
    try {
      final result = await fetchPage(status: _statusParam, page: 1);
      if (request != _listRequest) return;
      items = result.items;
      hasMore = result.hasMore;
      _page = result.currentPage ?? 1;
      loadMoreFailed = false;
    } catch (e) {
      debugPrint('Supplier payables request failed: $e');
      if (request == _listRequest) error = e.toString();
    } finally {
      if (request == _listRequest) {
        isLoading = false;
        _notify();
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    final request = _listRequest;
    isLoadingMore = true;
    loadMoreFailed = false;
    _notify();
    try {
      final nextPage = _page + 1;
      final result = await fetchPage(status: _statusParam, page: nextPage);
      if (request != _listRequest) return;
      items = [...items, ...result.items];
      hasMore = result.hasMore;
      _page = result.currentPage ?? nextPage;
    } catch (e) {
      debugPrint('Loading more supplier payables failed: $e');
      if (request == _listRequest) loadMoreFailed = true;
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  String? get _statusParam => selectedStatus.isEmpty ? null : selectedStatus;

  /// One page of payables (`GET /supplier/payables`).
  @protected
  Future<SupplierPayablesPageModel> fetchPage({String? status, required int page}) =>
      api.fetchPayables(status: status, page: page);

  /// Totals by stage (`GET /supplier/wallet`).
  @protected
  Future<SupplierPayableTotals> fetchTotals() async => (await api.fetchWallet()).payables;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
