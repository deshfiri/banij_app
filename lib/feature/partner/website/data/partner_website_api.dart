import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../customer_messages/model/customer_message_response_model.dart';
import '../model/partner_website_models.dart';
import '../model/website_coupon_response_model.dart';
import '../model/website_integration_models.dart';
import '../model/website_order_models.dart';
import '../model/website_settings_models.dart';
import 'partner_website_endpoints.dart';

/// A refused partner-website call, with a message ready to show.
class PartnerWebsiteException implements Exception {
  final String message;
  final int? statusCode;

  /// `422 errors.<field>`: the first message for each field.
  final Map<String, String> fieldErrors;

  const PartnerWebsiteException(this.message, {this.statusCode, this.fieldErrors = const {}});

  @override
  String toString() => message;
}

/// Partner website requests: website detail and its wallet payments,
/// maintenance and sync; storefront settings; website orders and returns;
/// product selections; categories; and the
/// dropshipping catalogue to choose products from. Screens take an
/// optional instance (tests pass a fake that implements this class).
class PartnerWebsiteApi {
  static final PartnerWebsiteApi _singleton = PartnerWebsiteApi._internal();
  PartnerWebsiteApi._internal();
  static PartnerWebsiteApi get instance => _singleton;

  // ── Website (step 3) ──────────────────────────────────────────────────

  Future<WebsiteDetail> detail(String website) async =>
      WebsiteDetail.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.detail(website))));

  /// Pays one charge from the wallet; the server decides the amount.
  Future<WebsiteDetail> payCharge(WebsiteDetail website, String charge) async => WebsiteDetail.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.payCharge(website.id, charge))),
        previous: website,
      );

  Future<WebsiteDetail> renewDomain(WebsiteDetail website, String domain) async => WebsiteDetail.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.renewDomain(website.id, domain))),
        previous: website,
      );

  Future<WebsiteDetail> renewHosting(WebsiteDetail website, String hosting) async => WebsiteDetail.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.renewHosting(website.id, hosting))),
        previous: website,
      );

  Future<WebsiteDetail> setMaintenance(WebsiteDetail website, {required bool enabled, String? message}) async =>
      WebsiteDetail.fromJson(
        await _send(() => putHttp(PartnerWebsiteEndPoints.maintenance(website.id), _maintenanceBody(enabled, message))),
        previous: website,
      );

  static Map<String, dynamic> _maintenanceBody(bool enabled, String? message) => {
        'enabled': enabled,
        if (enabled && message != null && message.trim().isNotEmpty) 'message': message.trim(),
      };

  /// Pushes the catalogue and stock to the storefront (once a minute).
  Future<WebsiteDetail> sync(WebsiteDetail website) async => WebsiteDetail.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.sync(website.id))),
        previous: website,
      );

  // ── Storefront settings (step 4) ──────────────────────────────────────

  /// The shop's profile, the `themes`, the `image_limits` and
  /// `sms_verification`.
  Future<WebsiteSettingsPage> settings(String website) async =>
      WebsiteSettingsPage.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.settings(website))));

  /// Saves every field (the server wants the whole form each time).
  Future<WebsiteSettings> saveSettings(String website, WebsiteSettingsInput input) async => WebsiteSettings.fromJson(
        await _send(() => putHttp(PartnerWebsiteEndPoints.settings(website), input.toJson())),
      );

  /// Uploads the logo or banner (`multipart/form-data`, field `image`).
  Future<WebsiteSettings> uploadImage(
    String website,
    WebsiteImageAsset asset, {
    required String filePath,
    required String fileName,
  }) async {
    final form = FormData.fromMap({'image': await MultipartFile.fromFile(filePath, filename: fileName)});
    return WebsiteSettings.fromJson(
      await _send(() => postHttp(PartnerWebsiteEndPoints.settingsImage(website, asset.path), form)),
    );
  }

  Future<WebsiteSettings> removeImage(String website, WebsiteImageAsset asset) async => WebsiteSettings.fromJson(
        await _send(() => deleteHttp(PartnerWebsiteEndPoints.settingsImage(website, asset.path))),
      );

  /// Cash-on-delivery customers confirm with an SMS code at checkout.
  Future<WebsiteSettings> setSmsVerification(String website, {required bool enabled}) async =>
      WebsiteSettings.fromJson(
        await _send(() => putHttp(PartnerWebsiteEndPoints.smsVerification(website), {'enabled': enabled})),
      );

  /// Maintenance mode from the settings screen (same endpoint as
  /// [setMaintenance]); returns the website as settings.
  Future<WebsiteSettings> setStoreMaintenance(String website, {required bool enabled, String? message}) async =>
      WebsiteSettings.fromJson(
        await _send(() => putHttp(PartnerWebsiteEndPoints.maintenance(website), _maintenanceBody(enabled, message))),
      );

  // ── Storefront connection (step 8) ────────────────────────────────────

  /// Credentials (key id and hint only), webhook, deliveries, failures and
  /// the storefront's recent calls.
  Future<WebsiteIntegration> integration(String website) async =>
      WebsiteIntegration.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.integration(website))));

  /// Resends a failed webhook (`{delivery}` is its `event_id`).
  Future<WebsiteIntegration> retryDelivery(String website, String eventId) async => WebsiteIntegration.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.retryDelivery(website, eventId))),
      );

  /// Pushes the catalogue and stock now (once a minute; sooner is `422`).
  Future<void> syncStorefront(String website) => _send(() => postHttp(PartnerWebsiteEndPoints.sync(website)));

  // ── Website orders (step 7) ───────────────────────────────────────────

  /// Newest first, 20 per page; `search` matches the order reference, the
  /// storefront's reference or the customer's name.
  Future<WebsiteOrdersPage> orders(String website, {String? search, String? status, int page = 1}) async {
    final query = <String, String>{
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (status != null && status.isNotEmpty) 'status': status,
      if (page > 1) 'page': '$page',
    };
    return WebsiteOrdersPage.fromJson(
      await _send(() => getHttp(_withQuery(PartnerWebsiteEndPoints.orders(website), query))),
    );
  }

  Future<WebsiteOrderDetail> order(String website, String order) async =>
      WebsiteOrderDetail.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.order(website, order))));

  /// Cancels an unpaid order (only when `can.cancel`).
  Future<WebsiteOrderDetail> cancelOrder(String website, String order) async =>
      WebsiteOrderDetail.fromJson(await _send(() => postHttp(PartnerWebsiteEndPoints.cancelOrder(website, order))));

  /// Asks for a return for the customer (`201`, or `200` for a retry with
  /// the same key). The response is the return only.
  Future<void> requestReturn(String website, String order, ReturnRequestInput input) =>
      _send(() => postHttp(PartnerWebsiteEndPoints.orderReturns(website, order), input.toJson()));

  /// Withdraws a return before the goods come back.
  Future<WebsiteOrderDetail> cancelReturn(String website, String order, String ret) async => WebsiteOrderDetail.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.cancelReturn(website, order, ret))),
      );

  // ── Products (step 6A) ────────────────────────────────────────────────

  Future<WebsiteProductsPage> products(String website, {String? search, String? status, String? category, int page = 1}) async {
    final query = <String, String>{
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (status != null && status.isNotEmpty) 'status': status,
      if (category != null && category.isNotEmpty) 'category': category,
      if (page > 1) 'page': '$page',
    };
    return WebsiteProductsPage.fromJson(
      await _send(() => getHttp(_withQuery(PartnerWebsiteEndPoints.products(website), query))),
    );
  }

  /// Chooses a catalogue product ([publicId]) for the website: `selected`,
  /// not yet on sale.
  Future<WebsiteProduct> selectProduct(String website, String publicId) async => WebsiteProduct.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.products(website), {'product': publicId})),
      );

  /// Sends only the keys that changed ([changes]).
  Future<WebsiteProduct> updateProduct(String website, String selection, Map<String, dynamic> changes) async =>
      WebsiteProduct.fromJson(
        await _send(() => patchHttp(PartnerWebsiteEndPoints.product(website, selection), changes)),
      );

  Future<WebsiteProduct> setPublished(String website, String selection, {required bool published}) async =>
      WebsiteProduct.fromJson(
        await _send(() => putHttp(PartnerWebsiteEndPoints.publication(website, selection), {'published': published})),
      );

  /// Stops selling it here (`204`); the catalogue product is untouched.
  Future<void> removeProduct(String website, String selection) =>
      _send(() => deleteHttp(PartnerWebsiteEndPoints.product(website, selection)));

  // ── Categories (step 5) ───────────────────────────────────────────────

  Future<List<WebsiteCategory>> categories(String website) async =>
      WebsiteCategory.listFrom(await _send(() => getHttp(PartnerWebsiteEndPoints.categories(website))));

  Future<WebsiteCategory> addCategory(String website, String name) async => WebsiteCategory.fromJson(
        await _send(() => postHttp(PartnerWebsiteEndPoints.categories(website), {'name': name.trim()})),
      );

  Future<WebsiteCategory> updateCategory(String website, String category, {String? name, bool? isActive}) async =>
      WebsiteCategory.fromJson(
        await _send(() => patchHttp(PartnerWebsiteEndPoints.category(website, category), {
              'name': ?name?.trim(),
              'is_active': ?isActive,
            })),
      );

  /// Saves the whole arrangement: every category id, in display order.
  Future<List<WebsiteCategory>> reorderCategories(String website, List<String> order) async =>
      WebsiteCategory.listFrom(
        await _send(() => postHttp(PartnerWebsiteEndPoints.categoryOrder(website), {'order': order})),
      );

  /// `204`; its products only lose their category.
  Future<void> removeCategory(String website, String category) =>
      _send(() => deleteHttp(PartnerWebsiteEndPoints.category(website, category)));

  // ── Coupons ───────────────────────────────────────────────────────────

  Future<WebsiteCouponsResponseModel> getCoupons(String website) async =>
      WebsiteCouponsResponseModel.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.coupons(website))));

  Future<WebsiteCouponItem> createCoupon(String website, Map<String, dynamic> body) async {
    final res = await _send(() => postHttp(PartnerWebsiteEndPoints.coupons(website), body));
    final data = res['data'] ?? res;
    return WebsiteCouponItem.fromJson(data);
  }

  Future<WebsiteCouponItem> updateCoupon(String website, String couponId, Map<String, dynamic> body) async {
    final res = await _send(() => putHttp(PartnerWebsiteEndPoints.coupon(website, couponId), body));
    final data = res['data'] ?? res;
    return WebsiteCouponItem.fromJson(data);
  }

  Future<void> deleteCoupon(String website, String couponId) =>
      _send(() => deleteHttp(PartnerWebsiteEndPoints.coupon(website, couponId)));

  // ── Customer Messages ─────────────────────────────────────────────────

  Future<CustomerMessagesResponseModel> getMessages(String website) async =>
      CustomerMessagesResponseModel.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.messages(website))));

  // ── Dropshipping catalogue ────────────────────────────────────────────

  Future<DropshippingPage> dropshipping({String? search, int page = 1}) async {
    final query = <String, String>{
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (page > 1) 'page': '$page',
    };
    return DropshippingPage.fromJson(await _send(() => getHttp(_withQuery(PartnerWebsiteEndPoints.dropshipping(), query))));
  }

  Future<DropshippingDetail> dropshippingDetail(String slug) async =>
      DropshippingDetail.fromJson(await _send(() => getHttp(PartnerWebsiteEndPoints.dropshippingProduct(slug))));

  // ── Plumbing ──────────────────────────────────────────────────────────

  /// [_withQuery] and [_send] for the other partner APIs (customers), so
  /// every partner call builds its query and reads errors the same way.
  static String withQuery(String path, Map<String, String> query) => _withQuery(path, query);

  static Future<Map<String, dynamic>> sendJson(Future<Response> Function() request) => _send(request);

  static String _withQuery(String path, Map<String, String> query) =>
      query.isEmpty ? path : '$path?${Uri(queryParameters: query).query}';

  /// Runs the request; returns its JSON object (empty for `204`) or throws a
  /// [PartnerWebsiteException] with a readable message.
  static Future<Map<String, dynamic>> _send(Future<Response> Function() request) async {
    try {
      final response = await request();
      final code = response.statusCode ?? 0;
      if (code == 204) return const {};
      if (code >= 200 && code < 300) {
        final data = response.data is String && (response.data as String).isNotEmpty
            ? json.decode(response.data as String)
            : response.data;
        return data is Map ? Map<String, dynamic>.from(data) : const {};
      }
      throw PartnerWebsiteException(
        messageFor(code, response.data),
        statusCode: code,
        fieldErrors: fieldErrorsFor(response.data),
      );
    } on DioException catch (e) {
      throw PartnerWebsiteException(
        messageFor(e.response?.statusCode, e.response?.data),
        statusCode: e.response?.statusCode,
        fieldErrors: fieldErrorsFor(e.response?.data),
      );
    }
  }

  /// `errors.<field>` → the field's first message.
  static Map<String, String> fieldErrorsFor(Object? data) {
    final errors = data is Map ? data['errors'] : null;
    if (errors is! Map) return const {};
    return {
      for (final entry in errors.entries)
        if ((entry.value is List ? (entry.value as List).firstOrNull : entry.value) case final first? when '$first'.isNotEmpty)
          '${entry.key}': '$first',
    };
  }

  /// The first field error (`422 errors.<field>`), then `message`, then a
  /// line for the status code.
  static String messageFor(int? statusCode, Object? data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        final text = first is List && first.isNotEmpty ? first.first.toString() : first?.toString();
        if (text != null && text.isNotEmpty) return text;
      }
      final message = data['message']?.toString();
      if (message != null && message.isNotEmpty) return message;
    }
    return switch (statusCode) {
      403 => 'You do not have permission to do this.',
      404 => 'This item was not found. It may have been removed.',
      null => 'Could not reach the server. Check your connection and try again.',
      _ => 'Something went wrong. Please try again.',
    };
  }
}
