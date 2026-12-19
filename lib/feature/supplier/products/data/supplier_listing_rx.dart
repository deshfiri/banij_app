import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_listing_model.dart';
import 'supplier_listing_api.dart';

final class SupplierListingRx extends RxResponseInt<List<SupplierListingModel>> {
  static final SupplierListingRx _singleton = SupplierListingRx._internal();
  final SupplierListingApi _api = SupplierListingApi.instance;

  SupplierListingRx._internal()
      : super(
          empty: const [],
          dataFetcher: BehaviorSubject<List<SupplierListingModel>>(),
        );
  static SupplierListingRx get instance => _singleton;

  ValueStream<List<SupplierListingModel>> get listingsData => dataFetcher.stream;

  /// The supplier's listing requests (`GET /supplier/listings`).
  Future<List<SupplierListingModel>> fetchListings({String? status}) async {
    try {
      final data = await _api.fetchListings(status: status);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  // One listing and the writes below are kept off the list stream.

  Future<SupplierListingModel> fetchListing(String listing) =>
      rxRequest('Supplier listing request', () => _api.fetchListing(listing));

  Future<SupplierListingModel> createListing(Map<String, dynamic> payload) =>
      rxRequest('Supplier listing create', () => _api.createListing(payload));

  Future<SupplierListingModel> updateListing(String listing, Map<String, dynamic> payload) =>
      rxRequest('Supplier listing update', () => _api.updateListing(listing, payload));

  Future<SupplierListingModel> submitListing(String listing) =>
      rxRequest('Supplier listing submission', () => _api.submitListing(listing));

  Future<void> archiveListing(String listing) =>
      rxRequest('Supplier listing archive', () => _api.archiveListing(listing));
}
