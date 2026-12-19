import 'package:flutter/material.dart';

import '../../../../../../helpers/error_message.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../networks/api_access.dart';
import '../../../../../../providers/dashboard_provider.dart';
import '../../../model/payment_status.dart';
import '../../../model/wholesale_order_payment_model.dart';
import '../../payment/payment_checker.dart';
import '../../payment/payment_processing_screen.dart';
import '../../payment/payment_result_screen.dart';
import '../../sslcommerz_payment_screen.dart';

/// Gateway payment flows, following the mobile payments guide: call the
/// payment endpoint, open its `redirect_url` in [SslCommerzPaymentScreen],
/// then ask the server for the outcome — nothing the app sees on the
/// gateway decides it. No store credentials and no direct gateway calls.
abstract final class CheckoutPaymentFlow {
  /// Package activation payment (the `/checkout` APIs):
  ///
  /// 1. `POST /checkout {gateway, coupon}` → `redirect_url`
  /// 2. The gateway's hosted page in [SslCommerzPaymentScreen]
  /// 3. [PaymentProcessingScreen]: `POST /checkout/payment/verify`, then
  ///    `GET /checkout/payment` while `is_open`
  /// 4. [PaymentResultScreen] — success / failed / cancelled / pending,
  ///    with Try again (new attempt) and Check status again.
  ///
  /// Returns true only when the backend reports the payment as paid.
  static Future<bool> runActivationPayment(
    BuildContext context,
    DashboardProvider provider, {
    String? coupon,
    required String amountText,
  }) async {
    const checker = CheckoutPaymentChecker();
    attempt:
    while (true) {
      final url = await provider.startCheckoutPayment(coupon: coupon);
      if (url == null || !context.mounted) return false; // Error already shown.

      PaymentResultData result;
      if (url.isEmpty) {
        // Nothing to open: the backend says it is already settled.
        result = const PaymentResultData(PaymentStatus.paid);
      } else {
        final gateway = await SslCommerzPaymentScreen.open(context, url);
        if (!context.mounted) return false;
        result = await PaymentProcessingScreen.open(
          context,
          checker: checker,
          paymentUrl: url,
          gatewayOutcome: gateway.outcome,
        );
      }

      while (true) {
        if (!context.mounted) return false;
        final action = await PaymentResultScreen.open(context, result: result, amountText: amountText);
        if (!context.mounted) return false;
        switch (action) {
          case PaymentResultAction.done:
            return result.status == PaymentStatus.paid;
          case PaymentResultAction.retry:
            continue attempt;
          case PaymentResultAction.checkAgain:
            result = await PaymentProcessingScreen.open(
              context,
              checker: checker,
              paymentUrl: url.isEmpty ? null : url,
              gatewayOutcome: GatewayOutcome.unknown,
            );
          case PaymentResultAction.back:
            return false;
        }
      }
    }
  }

  /// Resumes a payment left open (app closed, or user left the processing
  /// screen): re-checks `GET /checkout/payment` and shows the result.
  static Future<bool> resumeActivationPayment(
    BuildContext context,
    DashboardProvider provider, {
    required String amountText,
  }) async {
    const checker = CheckoutPaymentChecker();
    var result = await PaymentProcessingScreen.open(context, checker: checker, gatewayOutcome: GatewayOutcome.unknown);
    while (true) {
      if (!context.mounted) return false;
      final action = await PaymentResultScreen.open(context, result: result, amountText: amountText, canRetry: false);
      if (!context.mounted) return false;
      if (action != PaymentResultAction.checkAgain) return result.status == PaymentStatus.paid;
      result = await PaymentProcessingScreen.open(context, checker: checker, gatewayOutcome: GatewayOutcome.unknown);
    }
  }

  /// Wallet top-up, after `POST /wallet/top-up` returned [paymentUrl]:
  /// the gateway page, then `POST /checkout/payment/verify` and
  /// `GET /checkout/payment` (the account's latest payment, which is this
  /// top-up). The wallet is credited only when the gateway settles.
  ///
  /// Returns true when the server reports the top-up as paid.
  static Future<bool> runWalletTopUp(BuildContext context, {required String paymentUrl, required String amountText}) async {
    const checker = CheckoutPaymentChecker();
    const walletStep = 'Wallet credited';
    final gateway = await SslCommerzPaymentScreen.open(context, paymentUrl);
    if (!context.mounted) return false;
    var result = await PaymentProcessingScreen.open(
      context,
      checker: checker,
      paymentUrl: paymentUrl,
      gatewayOutcome: gateway.outcome,
      finalStepLabel: walletStep,
    );
    while (true) {
      if (!context.mounted) return false;
      // A new top-up starts from the wallet screen with a fresh amount.
      final action = await PaymentResultScreen.open(context, result: result, amountText: amountText, canRetry: false);
      if (!context.mounted) return false;
      if (action != PaymentResultAction.checkAgain) return result.status == PaymentStatus.paid;
      result = await PaymentProcessingScreen.open(
        context,
        checker: checker,
        paymentUrl: paymentUrl,
        gatewayOutcome: GatewayOutcome.unknown,
        finalStepLabel: walletStep,
      );
    }
  }

  /// Wholesale order, after `POST /wholesale/orders` placed it:
  ///
  /// 1. Open its `redirect_url` (none when the wallet paid, or when the
  ///    gateway could not be opened — the order stays placed).
  /// 2. Send the gateway's return parameters to `…/payment/return` (or
  ///    `…/failed` / `…/cancelled`) and ask again while `checking`.
  /// 3. Try again: `POST /wholesale/orders/{order}/payment` for a new page.
  ///
  /// Returns true when the order is paid.
  static Future<bool> payWholesaleOrder(
    BuildContext context,
    WholesaleOrderPayment order, {
    required String amountText,
  }) async {
    var current = order;
    final orderId = order.orderId;

    attempt:
    while (true) {
      if (!context.mounted) return false;
      final url = current.redirectUrl;
      PaymentResultData result;
      if (current.isPaid) {
        result = const PaymentResultData(PaymentStatus.paid, message: 'Your order was paid from your wallet.');
      } else if (orderId == null || !current.hasGatewayPage) {
        result = PaymentResultData(
          PaymentStatus.unpaid,
          message: current.message ?? 'Your order is placed but the payment page could not be opened. You can try again.',
        );
      } else {
        final gateway = await SslCommerzPaymentScreen.open(context, url!);
        if (!context.mounted) return false;
        result = await PaymentProcessingScreen.open(
          context,
          checker: WholesaleOrderPaymentChecker(orderId: orderId, params: gateway.params),
          paymentUrl: url,
          gatewayOutcome: gateway.outcome,
        );
      }

      while (true) {
        if (!context.mounted) return false;
        final action = await PaymentResultScreen.open(
          context,
          result: result,
          amountText: amountText,
          canRetry: orderId != null,
        );
        if (!context.mounted) return false;
        switch (action) {
          case PaymentResultAction.done:
          case PaymentResultAction.back:
            return result.status == PaymentStatus.paid;
          case PaymentResultAction.retry:
            final next = await _continueWholesalePayment(orderId!);
            if (next == null) continue; // Error shown; stay on the result.
            current = next;
            continue attempt;
          case PaymentResultAction.checkAgain:
            if (orderId == null) continue;
            result = await PaymentProcessingScreen.open(
              context,
              checker: WholesaleOrderPaymentChecker(orderId: orderId),
              paymentUrl: current.hasGatewayPage ? current.redirectUrl : null,
              gatewayOutcome: GatewayOutcome.unknown,
            );
        }
      }
    }
  }

  /// `POST /wholesale/orders/{order}/payment`; null after showing the error
  /// (e.g. `503 gateway_unavailable`, or the order cannot be paid any more).
  static Future<WholesaleOrderPayment?> _continueWholesalePayment(String orderId) async {
    try {
      return await wholesaleOrderPaymentRxObj.payOrder(orderId);
    } catch (e) {
      final message = e.apiErrorMessage;
      ToastUtil.showErrorMessage(message.isNotEmpty ? message : 'Could not start the payment. Please try again.');
      return null;
    }
  }
}
