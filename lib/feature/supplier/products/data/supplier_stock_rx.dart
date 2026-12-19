import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_stock_model.dart';
import 'supplier_stock_api.dart';

final class SupplierStockRx extends RxResponseInt<List<SupplierStockOfferModel>> {
  static final SupplierStockRx _singleton = SupplierStockRx._internal();
  final SupplierStockApi _api = SupplierStockApi.instance;

  SupplierStockRx._internal()
      : super(
          empty: const [],
          dataFetcher: BehaviorSubject<List<SupplierStockOfferModel>>(),
        );
  static SupplierStockRx get instance => _singleton;

  ValueStream<List<SupplierStockOfferModel>> get stockData => dataFetcher.stream;

  /// Every offer with its stock and recent updates (`GET /supplier/stock`).
  Future<List<SupplierStockOfferModel>> fetchStockOffers() async {
    try {
      final data = await _api.fetchStockOffers();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// Sends a stock update for review. Kept off the stock stream.
  Future<void> submitStockUpdate({required String offerId, required int quantity, String? note}) => rxRequest(
        'Supplier stock update',
        () => _api.submitStockUpdate(offerId: offerId, quantity: quantity, note: note),
      );
}
