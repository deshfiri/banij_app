import 'package:flutter/widgets.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_listing_model.dart';

/// State of the Listing requests screen: the supplier's listing requests
/// with the search text applied on the device.
class SupplierListingsController extends ChangeNotifier {
  List<SupplierListingModel> listings = const [];
  bool isLoading = false;

  /// The search text as typed; matching trims it (see
  /// [SupplierListingModel.matches]).
  String search = '';

  /// The search box's text; the box reports each change to [setSearch].
  final searchController = TextEditingController();

  int _request = 0;
  bool _disposed = false;

  /// The listings matching [search].
  List<SupplierListingModel> get visibleListings =>
      listings.where((listing) => listing.matches(search)).toList(growable: false);

  /// Loads the listings. A pull to refresh, or the return from a new
  /// listing, passes [showLoader] false so the current rows stay until the
  /// new ones arrive. A failed load leaves the list empty.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      _notify();
    }
    try {
      final result = await fetchListings();
      if (request == _request) listings = result;
    } catch (_) {
      if (request == _request) listings = const [];
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  void setSearch(String value) {
    if (value == search) return;
    search = value;
    _notify();
  }

  /// The listings through the Rx (`GET /supplier/listings`).
  @protected
  Future<List<SupplierListingModel>> fetchListings() => supplierListingRxObj.fetchListings();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    searchController.dispose();
    super.dispose();
  }
}
