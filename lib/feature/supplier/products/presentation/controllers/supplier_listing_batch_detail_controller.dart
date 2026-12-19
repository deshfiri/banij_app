import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_listing_batch_model.dart';

/// State of the listing batch detail screen: the batch, seeded with the one
/// opened from the list and then reloaded, and the writes made from it.
class SupplierListingBatchDetailController extends ChangeNotifier {
  SupplierListingBatchModel batch;
  bool isLoading = false;

  int _request = 0;
  bool _disposed = false;

  SupplierListingBatchDetailController(this.batch);

  /// The id the batch routes take: the batch id, or its reference when it
  /// has none. Empty when the batch has neither.
  String get lotId => batch.id.isNotEmpty ? batch.id : batch.reference;

  /// A draft batch can still be changed and submitted.
  bool get isDraft => batch.status.toLowerCase().contains('draft');

  /// Reloads the batch. After a change [showLoader] is false so the batch
  /// on screen stays until the new one arrives; a failed load keeps it.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      _notify();
    }
    try {
      final result = await fetchBatch(lotId);
      if (request == _request) batch = result;
    } catch (_) {
      // The batch on screen stays as it was.
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// Sends the batch for review. Throws when it is refused.
  Future<void> submit() => sendSubmit(lotId);

  /// Removes [item] from the batch. Throws when it is refused.
  Future<void> archiveItem(SupplierListingBatchItem item) => sendArchiveItem(lotId, item.id);

  /// Archives the whole batch. Throws when it is refused.
  Future<void> archiveBatch() => sendArchiveBatch(lotId);

  /// The batch with its products through the Rx
  /// (`GET /supplier/listing-lots/{lot}`).
  @protected
  Future<SupplierListingBatchModel> fetchBatch(String lot) => supplierListingBatchRxObj.fetchBatch(lot);

  /// `POST /supplier/listing-lots/{lot}/submission` through the Rx.
  @protected
  Future<void> sendSubmit(String lot) => supplierListingBatchRxObj.submitBatch(lot);

  /// `POST /supplier/listing-lots/{lot}/items/{item}/archive` through the Rx.
  @protected
  Future<void> sendArchiveItem(String lot, String item) => supplierListingBatchRxObj.archiveBatchItem(lot, item);

  /// `POST /supplier/listing-lots/{lot}/archive` through the Rx.
  @protected
  Future<void> sendArchiveBatch(String lot) => supplierListingBatchRxObj.archiveBatch(lot);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
