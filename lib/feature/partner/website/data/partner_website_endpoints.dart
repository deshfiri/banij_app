/// Partner website API paths (relative to the base URL). `{website}` and the
/// other ids are the 26-character `id` values the API returns.
abstract final class PartnerWebsiteEndPoints {
  static String detail(String website) => '/websites/$website';
  static String payCharge(String website, String charge) => '/websites/$website/charges/$charge/payment';
  static String renewDomain(String website, String domain) => '/websites/$website/domains/$domain/renewal';
  static String renewHosting(String website, String hosting) => '/websites/$website/hostings/$hosting/renewal';
  static String maintenance(String website) => '/websites/$website/maintenance';
  static String sync(String website) => '/websites/$website/sync';

  static String settings(String website) => '/websites/$website/settings';
  static String settingsImage(String website, String asset) => '/websites/$website/settings/$asset';
  static String smsVerification(String website) => '/websites/$website/settings/sms-verification';

  static String integration(String website) => '/websites/$website/integration';
  static String retryDelivery(String website, String eventId) => '/websites/$website/deliveries/$eventId/retry';

  static String orders(String website) => '/websites/$website/orders';
  static String order(String website, String order) => '/websites/$website/orders/$order';
  static String cancelOrder(String website, String order) => '/websites/$website/orders/$order/cancellation';
  static String orderReturns(String website, String order) => '/websites/$website/orders/$order/returns';
  static String cancelReturn(String website, String order, String ret) =>
      '/websites/$website/orders/$order/returns/$ret/cancellation';

  static String products(String website) => '/websites/$website/products';
  static String product(String website, String selection) => '/websites/$website/products/$selection';
  static String publication(String website, String selection) => '/websites/$website/products/$selection/publication';

  static String categories(String website) => '/websites/$website/categories';
  static String category(String website, String category) => '/websites/$website/categories/$category';
  static String categoryOrder(String website) => '/websites/$website/categories/order';
  static String coupons(String website) => '/websites/$website/coupons';
  static String coupon(String website, String couponId) => '/websites/$website/coupons/$couponId';
  static String messages(String website) => '/websites/$website/messages';

  static String dropshipping() => '/catalog/dropshipping';
  static String dropshippingProduct(String slug) => '/catalog/dropshipping/$slug';
}
