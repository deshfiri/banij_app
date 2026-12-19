import 'package:flutter/widgets.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_listing_batch_model.dart';

/// State of the Listing batches screen: the supplier's batches, and the
/// search box with its text applied on the device.
class SupplierListingBatchesController extends ChangeNotifier {
  List<SupplierListingBatchModel> batches = const [];

  /// The search box; disposed with the controller.
  final TextEditingController searchController = TextEditingController();

  /// The search box text as typed ([SupplierListingBatchModel.matches]
  /// trims it).
  String search = '';
  bool isLoading = false;

  int _request = 0;
  bool _disposed = false;

  /// The batches matching [search].
  List<SupplierListingBatchModel> get visibleBatches =>
      batches.where((batch) => batch.matches(search)).toList(growable: false);

  /// Loads every batch, showing the placeholders until they arrive. A
  /// failed load leaves the list empty.
  Future<void> refresh() async {
    final request = ++_request;
    isLoading = true;
    _notify();
    try {
      final result = await fetchBatches();
      if (request == _request) batches = result;
    } catch (_) {
      if (request == _request) batches = const [];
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

  /// Every batch through the Rx (`GET /supplier/listing-lots`).
  @protected
  Future<List<SupplierListingBatchModel>> fetchBatches() => supplierListingBatchRxObj.fetchBatches();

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
