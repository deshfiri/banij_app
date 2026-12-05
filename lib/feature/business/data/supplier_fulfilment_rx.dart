import 'dart:developer';

import 'package:rxdart/rxdart.dart';

import '../../../networks/rx_base.dart';
import '../model/supplier_fulfilment_model.dart';
import 'supplier_fulfilment_api.dart';

final class SupplierFulfilmentRx extends RxResponseInt<SupplierFulfilmentPageModel> {
  static final SupplierFulfilmentRx _singleton = SupplierFulfilmentRx._internal();
  final SupplierFulfilmentApi _api = SupplierFulfilmentApi.instance;

  SupplierFulfilmentRx._internal()
      : super(
          empty: const SupplierFulfilmentPageModel(),
          dataFetcher: BehaviorSubject<SupplierFulfilmentPageModel>(),
        );
  static SupplierFulfilmentRx get instance => _singleton;

  ValueStream<SupplierFulfilmentPageModel> get fulfilmentData => dataFetcher.stream;

  /// One page of commitments (`GET /supplier/fulfilment`).
  Future<SupplierFulfilmentPageModel> fetchFulfilment({int page = 1}) async {
    try {
      final data = await _api.fetchFulfilment(page: page);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// Moves one commitment on and returns it updated. Kept off the list
  /// stream: a refused move must not show as a failed list.
  Future<SupplierFulfilmentModel> advance(
    String commitment, {
    required String action,
    String? reason,
    DateTime? expectedReadyAt,
  }) async {
    try {
      return await _api.advance(commitment, action: action, reason: reason, expectedReadyAt: expectedReadyAt);
    } catch (error) {
      log('Fulfilment advance ($action) failed: $error');
      rethrow;
    }
  }
}
