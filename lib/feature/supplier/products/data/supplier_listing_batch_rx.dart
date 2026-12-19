import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_listing_batch_model.dart';
import 'supplier_listing_batch_api.dart';

final class SupplierListingBatchRx extends RxResponseInt<List<SupplierListingBatchModel>> {
  static final SupplierListingBatchRx _singleton = SupplierListingBatchRx._internal();
  final SupplierListingBatchApi _api = SupplierListingBatchApi.instance;

  SupplierListingBatchRx._internal()
      : super(
          empty: const [],
          dataFetcher: BehaviorSubject<List<SupplierListingBatchModel>>(),
        );
  static SupplierListingBatchRx get instance => _singleton;

  ValueStream<List<SupplierListingBatchModel>> get batchesData => dataFetcher.stream;

  /// The supplier's listing batches (`GET /supplier/listing-lots`).
  Future<List<SupplierListingBatchModel>> fetchBatches() async {
    try {
      final data = await _api.fetchBatches();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  // One batch and the writes below are kept off the list stream.

  Future<SupplierListingBatchModel> fetchBatch(String lot) =>
      rxRequest('Supplier listing batch request', () => _api.fetchBatch(lot));

  Future<SupplierListingBatchModel> createBatch(String title) =>
      rxRequest('Supplier listing batch create', () => _api.createBatch(title));

  Future<Map<String, dynamic>> submitBatch(String lot) =>
      rxRequest('Supplier listing batch submission', () => _api.submitBatch(lot));

  Future<void> archiveBatch(String lot) =>
      rxRequest('Supplier listing batch archive', () => _api.archiveBatch(lot));

  Future<void> addBatchItem(String lot, Map<String, dynamic> payload) =>
      rxRequest('Supplier batch item create', () => _api.addBatchItem(lot, payload));

  Future<void> updateBatchItem(String lot, String item, Map<String, dynamic> payload) =>
      rxRequest('Supplier batch item update', () => _api.updateBatchItem(lot, item, payload));

  Future<void> archiveBatchItem(String lot, String item) =>
      rxRequest('Supplier batch item archive', () => _api.archiveBatchItem(lot, item));
}
