/// Supplier-portal API paths used by the supplier dashboard (relative to
/// the base URL, supplier bearer token). Sign-in and sign-out stay in
/// `EndPoints`.
final class SupplierEndPoints {
  SupplierEndPoints._();

  static String me() => "/supplier/auth/me";
  static String wallet() => "/supplier/wallet";
  static String walletTransactions() => "/supplier/wallet/transactions";
  static String offers() => "/supplier/offers";
  static String stock() => "/supplier/stock";
  static String listings({String? status}) => status == null
      ? "/supplier/listings"
      : "/supplier/listings?status=$status";
  static String listingBatches() => "/supplier/listing-lots";
  static String listingBatch(String lot) => "/supplier/listing-lots/$lot";
  static String submitListingBatch(String lot) =>
      "/supplier/listing-lots/$lot/submission";
  static String withdrawals() => "/supplier/withdrawals";
  static String withdrawalOptions() => "/supplier/withdrawals/options";
  static String withdrawalDetail(String id) => "/supplier/withdrawals/$id";
}
