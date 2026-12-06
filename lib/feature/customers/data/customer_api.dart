import '../../../networks/dio/dio.dart';
import '../../partner_website/data/partner_website_api.dart';
import '../model/customer_models.dart';
import 'customer_endpoints.dart';

/// Partner customer requests: the customers who bought from the account's
/// storefronts and connected stores, and one customer with their orders.
/// Needs a partner token and an activated business; staff also need order
/// access. Failures throw a [PartnerWebsiteException] with a readable
/// message (`404` for a customer that is not this account's). Screens take
/// an optional instance (tests pass a fake that implements this class).
class CustomerApi {
  static final CustomerApi _singleton = CustomerApi._internal();
  CustomerApi._internal();
  static CustomerApi get instance => _singleton;

  /// One page of `GET /customers`. Leave a filter null for the server's
  /// default (every source and store, registered customers).
  Future<CustomersPage> fetchCustomers({
    int page = 1,
    String? search,
    String? source,
    String? store,
    String? audience,
  }) async {
    final query = <String, String>{
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (source != null && source.isNotEmpty) 'source': source,
      if (store != null && store.isNotEmpty) 'store': store,
      if (audience != null && audience.isNotEmpty) 'audience': audience,
      if (page > 1) 'page': '$page',
    };
    return CustomersPage.fromJson(
      await PartnerWebsiteApi.sendJson(
        () => getHttp(PartnerWebsiteApi.withQuery(CustomerEndPoints.customers(), query)),
      ),
    );
  }

  /// `GET /customers/{source}/{customer}`: [source] is the row's `kind`.
  Future<CustomerDetail> fetchCustomer(String source, String customer) async => CustomerDetail.fromJson(
        await PartnerWebsiteApi.sendJson(() => getHttp(CustomerEndPoints.customer(source, customer))),
      );
}
