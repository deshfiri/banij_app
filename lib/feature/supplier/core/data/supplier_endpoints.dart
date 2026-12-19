/// Supplier-portal API paths used by the supplier dashboard (relative to
/// the base URL, supplier bearer token). Sign-in and sign-out stay in
/// `EndPoints`.
final class SupplierEndPoints {
  SupplierEndPoints._();

  static String me() => "/supplier/auth/me";

  /// The business details on file; `PATCH` here changes the contact
  /// person, business address and preferred language.
  static String profile() => "/supplier/profile";

  /// Status and, once operational, the headline figures.
  static String dashboard() => "/supplier/dashboard";

  /// The KYC round: what is asked, what has been given, past decisions.
  static String kyc() => "/supplier/kyc";

  /// The supplier's addresses (registered, pickup, return), default first;
  /// `POST` here adds one.
  static String addresses() => "/supplier/addresses";

  /// One of the supplier's addresses; `PUT` here replaces it.
  static String address(String id) =>
      "/supplier/addresses/${Uri.encodeComponent(id)}";

  /// The supplier's notifications, newest first, 20 to a page.
  static String notifications({int? page}) => page == null
      ? "/supplier/notifications"
      : "/supplier/notifications?page=$page";

  /// Marks every unread notification read.
  static String readAllNotifications() => "/supplier/notifications/read";

  /// Marks one notification read.
  static String readNotification(String id) =>
      "/supplier/notifications/${Uri.encodeComponent(id)}/read";

  static String wallet() => "/supplier/wallet";
  static String walletTransactions() => "/supplier/wallet/transactions";
  static String offers({int? page}) =>
      page == null ? "/supplier/offers" : "/supplier/offers?page=$page";
  static String offer(String id) =>
      "/supplier/offers/${Uri.encodeComponent(id)}";
  static String stock() => "/supplier/stock";
  static String stockUpdates(String offer) =>
      "/supplier/offers/${Uri.encodeComponent(offer)}/stock-updates";
  static String listings({String? status}) => status == null
      ? "/supplier/listings"
      : "/supplier/listings?status=$status";
  static String listing(String listing) => "/supplier/listings/$listing";
  static String submitListing(String listing) =>
      "/supplier/listings/$listing/submission";
  static String archiveListing(String listing) =>
      "/supplier/listings/$listing/archive";
  static String listingBatches() => "/supplier/listing-lots";
  static String listingBatch(String lot) =>
      "/supplier/listing-lots/${Uri.encodeComponent(lot)}";
  static String listingBatchItems(String lot) => "${listingBatch(lot)}/items";
  static String archiveListingBatch(String lot) =>
      "${listingBatch(lot)}/archive";
  static String listingBatchItem(String lot, String item) =>
      "${listingBatchItems(lot)}/${Uri.encodeComponent(item)}";
  static String archiveListingBatchItem(String lot, String item) =>
      "${listingBatchItem(lot, item)}/archive";
  static String submitListingBatch(String lot) =>
      "/supplier/listing-lots/$lot/submission";
  static String withdrawals() => "/supplier/withdrawals";
  static String withdrawalOptions() => "/supplier/withdrawals/options";
  static String withdrawalDetail(String id) =>
      "/supplier/withdrawals/${Uri.encodeComponent(id)}";
  static String payables({String? status, int? page}) {
    final queryParameters = <String, String>{
      if (status != null && status.isNotEmpty) 'status': status,
      if (page != null) 'page': page.toString(),
    };
    if (queryParameters.isEmpty) return "/supplier/payables";
    return "/supplier/payables?${Uri(queryParameters: queryParameters).query}";
  }

  static String payable(String id) =>
      "/supplier/payables/${Uri.encodeComponent(id)}";

  /// Order lines allocated to the supplier, newest first, 20 to a page.
  static String allocations({int? page}) =>
      page == null ? "/supplier/allocations" : "/supplier/allocations?page=$page";

  /// One allocated line with the reversals on its payable.
  static String allocation(String item) =>
      "/supplier/allocations/${Uri.encodeComponent(item)}";

  /// The supplier's fulfilment commitments, newest first, 20 to a page.
  static String fulfilment({int? page}) =>
      page == null ? "/supplier/fulfilment" : "/supplier/fulfilment?page=$page";

  /// One commitment with its status history.
  static String fulfilmentCommitment(String commitment) =>
      "/supplier/fulfilment/${Uri.encodeComponent(commitment)}";

  /// Moves a commitment on (`confirm`, `decline`, `start_preparing`,
  /// `mark_ready`).
  static String advanceFulfilment(String commitment) =>
      "/supplier/fulfilment/${Uri.encodeComponent(commitment)}/advance";
}
