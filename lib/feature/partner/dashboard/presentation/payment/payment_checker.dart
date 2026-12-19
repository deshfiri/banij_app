import 'dart:developer';

import '../../../../../networks/api_access.dart';
import '../../model/checkout_model.dart';
import '../../model/payment_status.dart';
import '../../model/wholesale_order_payment_model.dart';
import '../sslcommerz_payment_screen.dart';
import 'payment_result_screen.dart';

/// One answer from the server about a payment, as the processing and
/// result screens show it.
class PaymentCheck {
  final PaymentStatus status;

  /// Waiting longer will not change the answer.
  final bool isFinal;

  /// The server's own status word, for the badge.
  final String? rawStatus;
  final String? message;

  /// `GET /checkout/payment` answer, for activation and top-up payments.
  final CheckoutModel? payment;

  const PaymentCheck({required this.status, required this.isFinal, this.rawStatus, this.message, this.payment});

  /// A closed attempt whose status says nothing final reads as failed.
  factory PaymentCheck.fromCheckout(CheckoutModel model) {
    final status = model.paymentStatus;
    final done = status.isFinal || model.isFinal;
    return PaymentCheck(
      status: done && !status.isFinal ? PaymentStatus.failed : status,
      isFinal: done,
      rawStatus: model.status,
      payment: model,
    );
  }

  factory PaymentCheck.fromWholesale(WholesalePaymentResult result) => PaymentCheck(
        status: result.status,
        isFinal: result.isFinal,
        rawStatus: result.outcome == WholesalePaymentOutcome.unknown ? result.paymentState : result.outcome.name,
        message: _wholesaleMessage(result),
      );

  /// The server's message, else a line for outcomes the result screen has
  /// no wording of its own for.
  static String? _wholesaleMessage(WholesalePaymentResult result) {
    final server = result.message?.trim();
    if (server != null && server.isNotEmpty) return server;
    return switch (result.outcome) {
      WholesalePaymentOutcome.held => 'Your payment was received and is being reviewed. The order will update once it is approved.',
      WholesalePaymentOutcome.reconciling =>
        'Your payment is being matched with the gateway. Do not pay again — the order will update shortly.',
      _ => null,
    };
  }

  PaymentResultData toResult() => PaymentResultData(status, payment: payment, message: message);
}

/// How the processing screen asks the server about one payment.
abstract class PaymentChecker {
  /// First check after the gateway page closed, given what it suggested.
  /// Null when the request failed.
  Future<PaymentCheck?> first(GatewayOutcome hint);

  /// Repeated check while the answer is not final. Null when it failed.
  Future<PaymentCheck?> poll();
}

/// Activation and wallet top-up payments: `POST /checkout/payment/verify`
/// (asks the gateway now), then `GET /checkout/payment` while it is open.
/// That endpoint reports the account's latest payment of any purpose.
class CheckoutPaymentChecker implements PaymentChecker {
  const CheckoutPaymentChecker();

  @override
  Future<PaymentCheck?> first(GatewayOutcome hint) async {
    // The payer cancelled on the gateway: nothing to ask it, just read.
    if (hint == GatewayOutcome.cancelled) return poll();
    try {
      return PaymentCheck.fromCheckout(await checkoutRxObj.verify());
    } catch (error) {
      log('Checkout verify failed: $error');
      return null;
    }
  }

  @override
  Future<PaymentCheck?> poll() async {
    try {
      return PaymentCheck.fromCheckout(await checkoutRxObj.paymentStatus());
    } catch (error) {
      log('Checkout payment status failed: $error');
      return null;
    }
  }
}

/// A wholesale order payment: the gateway's return parameters are sent to
/// `…/payment/return` (or `…/failed` / `…/cancelled` when the gateway said
/// so), and `return` is asked again while the outcome is `checking`.
class WholesaleOrderPaymentChecker implements PaymentChecker {
  final String orderId;

  /// Query parameters of the gateway's return page.
  final Map<String, String> params;

  const WholesaleOrderPaymentChecker({required this.orderId, this.params = const {}});

  @override
  Future<PaymentCheck?> first(GatewayOutcome hint) async {
    try {
      switch (hint) {
        case GatewayOutcome.cancelled:
          final result = await wholesaleOrderPaymentRxObj.reportCancelled(orderId, params);
          // Changes nothing by itself: still cancelled unless it says paid.
          return result.status == PaymentStatus.paid
              ? PaymentCheck.fromWholesale(result)
              : PaymentCheck(status: PaymentStatus.cancelled, isFinal: true, message: result.message);
        case GatewayOutcome.failed:
          final result = await wholesaleOrderPaymentRxObj.reportFailed(orderId, params);
          return result.status == PaymentStatus.paid
              ? PaymentCheck.fromWholesale(result)
              : PaymentCheck(status: PaymentStatus.failed, isFinal: true, message: result.message);
        case GatewayOutcome.success:
        case GatewayOutcome.unknown:
          return await poll();
      }
    } catch (error) {
      log('Wholesale payment report failed: $error');
      return null;
    }
  }

  @override
  Future<PaymentCheck?> poll() async {
    try {
      return PaymentCheck.fromWholesale(await wholesaleOrderPaymentRxObj.reportReturn(orderId, params));
    } catch (error) {
      log('Wholesale payment return failed: $error');
      return null;
    }
  }
}
