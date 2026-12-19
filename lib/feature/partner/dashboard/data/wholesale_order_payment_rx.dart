import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../model/wholesale_order_payment_model.dart';
import 'wholesale_order_payment_api.dart';

/// Streams the latest placed / paid wholesale order; the gateway outcome
/// reports are returned directly.
final class WholesaleOrderPaymentRx extends RxResponseInt<WholesaleOrderPayment?> {
  final WholesaleOrderPaymentApi _api = WholesaleOrderPaymentApi.instance;

  WholesaleOrderPaymentRx()
      : super(
          empty: null,
          dataFetcher: BehaviorSubject<WholesaleOrderPayment?>(),
        );

  ValueStream<WholesaleOrderPayment?> get orderPayment => dataFetcher.stream;

  Future<WholesaleOrderPayment> placeOrder({required String fingerprint, String? customerNote}) async {
    try {
      return handleSuccessWithReturn(await _api.placeOrder(fingerprint: fingerprint, customerNote: customerNote));
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<WholesaleOrderPayment> payOrder(String orderId, {String? paymentMethod}) async {
    try {
      return handleSuccessWithReturn(await _api.payOrder(orderId, paymentMethod: paymentMethod));
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<WholesalePaymentResult> reportReturn(String orderId, Map<String, String> params) =>
      _api.reportReturn(orderId, params);

  Future<WholesalePaymentResult> reportFailed(String orderId, Map<String, String> params) =>
      _api.reportFailed(orderId, params);

  Future<WholesalePaymentResult> reportCancelled(String orderId, Map<String, String> params) =>
      _api.reportCancelled(orderId, params);
}
