import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../model/payment_model.dart';
import 'payment_api.dart';

final class PaymentRx extends RxResponseInt<PaymentMethodResponseModel> {
  final PaymentApi _api = PaymentApi.instance;

  PaymentRx()
      : super(
          empty: PaymentMethodResponseModel(data: []),
          dataFetcher: BehaviorSubject<PaymentMethodResponseModel>(),
        );

  ValueStream get getPaymentData => dataFetcher.stream;

  Future<PaymentMethodResponseModel> fetchPaymentMethods() async {
    try {
      PaymentMethodResponseModel data = await _api.getPaymentMethods();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<dynamic> addPayoutMethod(Map<String, dynamic> body) async {
    try {
      var data = await _api.addPayoutMethod(body);
      return data;
    } catch (error) {
      rethrow;
    }
  }

  Future<dynamic> updatePayoutMethod(String methodId, Map<String, dynamic> body) async {
    try {
      var data = await _api.updatePayoutMethod(methodId, body);
      return data;
    } catch (error) {
      rethrow;
    }
  }
}
