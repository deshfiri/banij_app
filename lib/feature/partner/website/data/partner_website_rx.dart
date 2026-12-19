import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/partner_website_models.dart';
import '../model/website_integration_models.dart';
import '../model/website_order_models.dart';
import '../model/website_settings_models.dart';
import 'partner_website_api.dart';

/// Partner website requests through the app's Rx layer. The website detail
/// is the stream; everything else (settings, storefront connection, orders,
/// products, categories, catalogue and every write) is kept off it and
/// returned to the caller. Failures are logged and rethrown unchanged
/// ([PartnerWebsiteException] with its message and field errors).
final class PartnerWebsiteRx extends RxResponseInt<WebsiteDetail?> {
  /// The shared Rx over the real API (`partnerWebsiteRxObj`).
  static final PartnerWebsiteRx instance = PartnerWebsiteRx._(PartnerWebsiteApi.instance);

  final PartnerWebsiteApi _api;

  PartnerWebsiteRx._(this._api)
      : super(
          empty: null,
          dataFetcher: BehaviorSubject<WebsiteDetail?>(),
        );

  /// The Rx for [api]: the shared one for the real API, a separate one
  /// around another implementation (tests pass a fake).
  factory PartnerWebsiteRx.of(PartnerWebsiteApi api) =>
      identical(api, PartnerWebsiteApi.instance) ? instance : PartnerWebsiteRx._(api);

  ValueStream<WebsiteDetail?> get detailData => dataFetcher.stream;

  // ── Website ───────────────────────────────────────────────────────────

  Future<WebsiteDetail> detail(String website) async {
    try {
      final data = await _api.detail(website);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<WebsiteDetail> payCharge(WebsiteDetail website, String charge) =>
      rxRequest('Website charge payment', () => _api.payCharge(website, charge));

  Future<WebsiteDetail> renewDomain(WebsiteDetail website, String domain) =>
      rxRequest('Website domain renewal', () => _api.renewDomain(website, domain));

  Future<WebsiteDetail> renewHosting(WebsiteDetail website, String hosting) =>
      rxRequest('Website hosting renewal', () => _api.renewHosting(website, hosting));

  Future<WebsiteDetail> setMaintenance(WebsiteDetail website, {required bool enabled, String? message}) =>
      rxRequest('Website maintenance', () => _api.setMaintenance(website, enabled: enabled, message: message));

  Future<WebsiteDetail> sync(WebsiteDetail website) => rxRequest('Website sync', () => _api.sync(website));

  // ── Storefront settings ───────────────────────────────────────────────

  Future<WebsiteSettingsPage> settings(String website) =>
      rxRequest('Website settings request', () => _api.settings(website));

  Future<WebsiteSettings> saveSettings(String website, WebsiteSettingsInput input) =>
      rxRequest('Website settings save', () => _api.saveSettings(website, input));

  Future<WebsiteSettings> uploadImage(
    String website,
    WebsiteImageAsset asset, {
    required String filePath,
    required String fileName,
  }) =>
      rxRequest(
        'Website image upload',
        () => _api.uploadImage(website, asset, filePath: filePath, fileName: fileName),
      );

  Future<WebsiteSettings> removeImage(String website, WebsiteImageAsset asset) =>
      rxRequest('Website image removal', () => _api.removeImage(website, asset));

  Future<WebsiteSettings> setSmsVerification(String website, {required bool enabled}) =>
      rxRequest('Website SMS verification', () => _api.setSmsVerification(website, enabled: enabled));

  Future<WebsiteSettings> setStoreMaintenance(String website, {required bool enabled, String? message}) =>
      rxRequest(
        'Website store maintenance',
        () => _api.setStoreMaintenance(website, enabled: enabled, message: message),
      );

  // ── Storefront connection ─────────────────────────────────────────────

  Future<WebsiteIntegration> integration(String website) =>
      rxRequest('Website integration request', () => _api.integration(website));

  Future<WebsiteIntegration> retryDelivery(String website, String eventId) =>
      rxRequest('Website webhook retry', () => _api.retryDelivery(website, eventId));

  Future<void> syncStorefront(String website) => rxRequest('Storefront sync', () => _api.syncStorefront(website));

  // ── Website orders ────────────────────────────────────────────────────

  Future<WebsiteOrdersPage> orders(String website, {String? search, String? status, int page = 1}) =>
      rxRequest('Website orders request', () => _api.orders(website, search: search, status: status, page: page));

  Future<WebsiteOrderDetail> order(String website, String order) =>
      rxRequest('Website order request', () => _api.order(website, order));

  Future<WebsiteOrderDetail> cancelOrder(String website, String order) =>
      rxRequest('Website order cancel', () => _api.cancelOrder(website, order));

  Future<void> requestReturn(String website, String order, ReturnRequestInput input) =>
      rxRequest('Website return request', () => _api.requestReturn(website, order, input));

  Future<WebsiteOrderDetail> cancelReturn(String website, String order, String ret) =>
      rxRequest('Website return cancel', () => _api.cancelReturn(website, order, ret));

  // ── Products ──────────────────────────────────────────────────────────

  Future<WebsiteProductsPage> products(
    String website, {
    String? search,
    String? status,
    String? category,
    int page = 1,
  }) =>
      rxRequest(
        'Website products request',
        () => _api.products(website, search: search, status: status, category: category, page: page),
      );

  Future<WebsiteProduct> selectProduct(String website, String publicId) =>
      rxRequest('Website product select', () => _api.selectProduct(website, publicId));

  Future<WebsiteProduct> updateProduct(String website, String selection, Map<String, dynamic> changes) =>
      rxRequest('Website product update', () => _api.updateProduct(website, selection, changes));

  Future<WebsiteProduct> setPublished(String website, String selection, {required bool published}) =>
      rxRequest('Website product publication', () => _api.setPublished(website, selection, published: published));

  Future<void> removeProduct(String website, String selection) =>
      rxRequest('Website product removal', () => _api.removeProduct(website, selection));

  // ── Categories ────────────────────────────────────────────────────────

  Future<List<WebsiteCategory>> categories(String website) =>
      rxRequest('Website categories request', () => _api.categories(website));

  Future<WebsiteCategory> addCategory(String website, String name) =>
      rxRequest('Website category add', () => _api.addCategory(website, name));

  Future<WebsiteCategory> updateCategory(String website, String category, {String? name, bool? isActive}) =>
      rxRequest('Website category update', () => _api.updateCategory(website, category, name: name, isActive: isActive));

  Future<List<WebsiteCategory>> reorderCategories(String website, List<String> order) =>
      rxRequest('Website categories reorder', () => _api.reorderCategories(website, order));

  Future<void> removeCategory(String website, String category) =>
      rxRequest('Website category removal', () => _api.removeCategory(website, category));

  // ── Dropshipping catalogue ────────────────────────────────────────────

  Future<DropshippingPage> dropshipping({String? search, int page = 1}) =>
      rxRequest('Dropshipping catalogue request', () => _api.dropshipping(search: search, page: page));

  Future<DropshippingDetail> dropshippingDetail(String slug) =>
      rxRequest('Dropshipping product request', () => _api.dropshippingDetail(slug));
}
