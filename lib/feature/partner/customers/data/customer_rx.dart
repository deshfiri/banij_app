import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/customer_models.dart';
import 'customer_api.dart';

/// Partner customer requests through the app's Rx layer. The latest list
/// page is the stream; one customer's detail is kept off it and returned to
/// the caller. Failures are logged and rethrown unchanged.
final class CustomerRx extends RxResponseInt<CustomersPage?> {
  /// The shared Rx over the real API (`customerRxObj`).
  static final CustomerRx instance = CustomerRx._(CustomerApi.instance);

  final CustomerApi _api;

  CustomerRx._(this._api)
      : super(
          empty: null,
          dataFetcher: BehaviorSubject<CustomersPage?>(),
        );

  /// The Rx for [api]: the shared one for the real API, a separate one
  /// around another implementation (tests pass a fake).
  factory CustomerRx.of(CustomerApi api) => identical(api, CustomerApi.instance) ? instance : CustomerRx._(api);

  ValueStream<CustomersPage?> get customersData => dataFetcher.stream;

  Future<CustomersPage> fetchCustomers({
    int page = 1,
    String? search,
    String? source,
    String? store,
    String? audience,
  }) async {
    try {
      final data = await _api.fetchCustomers(
        page: page,
        search: search,
        source: source,
        store: store,
        audience: audience,
      );
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<CustomerDetail> fetchCustomer(String source, String customer) =>
      rxRequest('Customer detail request', () => _api.fetchCustomer(source, customer));
}
