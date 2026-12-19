import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/wholesale_order_payment_model.dart';

/// Placing and paying a wholesale order (see MOBILE_PAYMENTS: "Wholesale
/// order payment"). The server works out every amount; the app only sends
/// the confirmed checkout's fingerprint and, optionally, a payment method.
final class WholesaleOrderPaymentApi {
  static final WholesaleOrderPaymentApi _singleton = WholesaleOrderPaymentApi._internal();
  WholesaleOrderPaymentApi._internal();
  static WholesaleOrderPaymentApi get instance => _singleton;

  /// `POST /wholesale/orders`: places the order for the confirmed checkout
  /// and starts its payment. Repeating it returns the same order.
  Future<WholesaleOrderPayment> placeOrder({required String fingerprint, String? customerNote}) async {
    final json = await _post(EndPoints.wholesaleOrders(), {
      'fingerprint': fingerprint,
      if (customerNote != null && customerNote.trim().isNotEmpty) 'customer_note': customerNote.trim(),
    });
    return WholesaleOrderPayment.fromJson(json);
  }

  /// `POST /wholesale/orders/{order}/payment`: a new attempt for an order
  /// still waiting for payment, optionally with another [paymentMethod].
  Future<WholesaleOrderPayment> payOrder(String orderId, {String? paymentMethod}) async {
    final json = await _post(EndPoints.wholesaleOrderPayment(orderId), {
      if (paymentMethod != null && paymentMethod.isNotEmpty) 'payment_method': paymentMethod,
    });
    return WholesaleOrderPayment.fromJson(json);
  }

  /// `POST …/payment/return` with the gateway's return query parameters.
  /// The server asks the gateway and answers with the outcome.
  Future<WholesalePaymentResult> reportReturn(String orderId, Map<String, String> params) async =>
      WholesalePaymentResult.fromJson(await _post(EndPoints.wholesaleOrderPaymentReturn(orderId), params));

  /// `POST …/payment/failed`: changes nothing by itself.
  Future<WholesalePaymentResult> reportFailed(String orderId, Map<String, String> params) async =>
      WholesalePaymentResult.fromJson(await _post(EndPoints.wholesaleOrderPaymentFailed(orderId), params));

  /// `POST …/payment/cancelled`: changes nothing by itself.
  Future<WholesalePaymentResult> reportCancelled(String orderId, Map<String, String> params) async =>
      WholesalePaymentResult.fromJson(await _post(EndPoints.wholesaleOrderPaymentCancelled(orderId), params));

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    try {
      final Response response = await postHttp(path, body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is String ? json.decode(response.data as String) : response.data;
        if (data is Map) return Map<String, dynamic>.from(data);
      }
      throw DataSource.DEFAULT.getFailure();
    } on DioException catch (dioError) {
      throw Exception(errorMessageOf(dioError.response?.statusCode, dioError.response?.data) ?? dioError.message);
    }
  }

  /// Readable reason for a failed call: the first field error, then
  /// `message`, then a known error code (`503 gateway_unavailable`, `403
  /// wholesale_not_allowed`). Null when the answer has none.
  static String? errorMessageOf(int? statusCode, Object? data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        final text = first is List && first.isNotEmpty ? first.first.toString() : first?.toString();
        if (text != null && text.isNotEmpty) return text;
      }
      final message = data['message']?.toString();
      if (message != null && message.isNotEmpty && !RegExp(r'^[a-z_]+$').hasMatch(message)) return message;
      final code = (data['code'] ?? data['error'] ?? message)?.toString();
      if (code == 'gateway_unavailable') return 'The payment gateway is unavailable right now. Please try again shortly.';
      if (code == 'wholesale_not_allowed') return 'Your account cannot place wholesale orders.';
      if (code != null && code.isNotEmpty) return code;
    }
    if (statusCode == 503) return 'The payment gateway is unavailable right now. Please try again shortly.';
    return null;
  }
}
