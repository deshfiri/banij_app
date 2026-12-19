import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_listing_model.dart';

/// State of the listing request detail screen: the one listing it shows,
/// seeded with the listing it was opened with, and its submit and archive
/// actions.
class SupplierListingDetailController extends ChangeNotifier {
  SupplierListingModel listing;
  bool isLoading = false;

  int _request = 0;
  bool _disposed = false;

  SupplierListingDetailController(this.listing);

  /// A draft (or editable) request: it can be submitted or archived.
  bool get isDraft => listing.status.toLowerCase().contains('draft') || listing.status.isEmpty || listing.isEditable;

  bool get isUnderReview => listing.status.toLowerCase().contains('review');

  /// What the API knows the listing by: its id, else its reference.
  String get _listingKey => listing.id.isNotEmpty ? listing.id : listing.reference;

  /// Reloads the listing. A pull to refresh, or the reload after a submit,
  /// passes [showLoader] false. A failed load keeps what is shown.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      _notify();
    }
    try {
      final result = await fetchListing(_listingKey);
      if (request == _request) listing = result;
    } catch (_) {
      // What is shown stays on screen.
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// Submits the draft for review. Throws when the request fails; the
  /// screen shows the toast, then reloads without the loader.
  Future<void> submit() => submitListing(_listingKey);

  /// Archives the draft. Throws when the request fails; the screen shows
  /// the toast and closes.
  Future<void> archive() => archiveListing(_listingKey);

  /// The listing through the Rx (`GET /supplier/listings/{listing}`).
  @protected
  Future<SupplierListingModel> fetchListing(String listing) => supplierListingRxObj.fetchListing(listing);

  /// The submission through the Rx (`POST /supplier/listings/{listing}/submission`).
  @protected
  Future<SupplierListingModel> submitListing(String listing) => supplierListingRxObj.submitListing(listing);

  /// The archive through the Rx (`POST /supplier/listings/{listing}/archive`).
  @protected
  Future<void> archiveListing(String listing) => supplierListingRxObj.archiveListing(listing);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
