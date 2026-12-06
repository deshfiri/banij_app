import 'package:flutter/widgets.dart';

import '../../../partner_website/data/partner_website_api.dart' show PartnerWebsiteException;
import '../../data/customer_api.dart';
import '../../data/customer_rx.dart';
import '../../model/customer_models.dart';

/// One customer's detail: shows the list row at once, then fills in the
/// server's copy and their orders in that store.
class CustomerDetailController extends ChangeNotifier {
  /// The row that was tapped.
  final CustomerSummary initial;
  final CustomerApi api;

  /// Requests go through the Rx over [api] (`customerRxObj` for the app's).
  late final CustomerRx _rx = CustomerRx.of(api);

  CustomerDetailController(this.initial, {CustomerApi? api}) : api = api ?? CustomerApi.instance;

  CustomerDetail? detail;
  bool isLoading = false;
  String? error;

  /// The server has no such customer for this account (`404`).
  bool notFound = false;
  bool _disposed = false;

  /// The server's copy, with anything it left out taken from the list row.
  CustomerSummary get customer => detail?.customer.withFallback(initial) ?? initial;
  List<CustomerOrder> get orders => detail?.orders ?? const [];
  String? get address => detail?.address;

  Future<void> load() async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    notFound = false;
    _notify();
    try {
      detail = await _rx.fetchCustomer(initial.kind, initial.id);
    } catch (e) {
      notFound = e is PartnerWebsiteException && e.statusCode == 404;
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
