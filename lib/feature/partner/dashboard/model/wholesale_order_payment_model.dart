import 'payment_status.dart';

/// A wholesale order and where to pay it: the answer of `POST /wholesale/orders`
/// (place the order) and of `POST /wholesale/orders/{order}/payment` (continue
/// to payment).
class WholesaleOrderPayment {
  /// Route key of the order (`{order}` in `/wholesale/orders/{order}/…`).
  final String? orderId;
  final String? reference;

  /// Gateway page to open. Null when the wallet paid, or when the gateway
  /// could not be opened ([message] says why; the order stays placed).
  final String? redirectUrl;
  final String? message;

  /// The order's own payment state (`payment_state` / `payment_status`).
  final String? paymentState;

  /// `can.pay`: the order still waits for payment.
  final bool canPay;

  const WholesaleOrderPayment({
    this.orderId,
    this.reference,
    this.redirectUrl,
    this.message,
    this.paymentState,
    this.canPay = false,
  });

  factory WholesaleOrderPayment.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : const <String, dynamic>{};
    // The order is `data`, or `data.order` in some answers.
    final order = data['order'] is Map ? Map<String, dynamic>.from(data['order'] as Map) : data;
    final can = json['can'] is Map ? json['can'] as Map : (order['can'] is Map ? order['can'] as Map : const {});
    String? text(Object? value) {
      final s = value?.toString().trim();
      return s == null || s.isEmpty || s == 'null' ? null : s;
    }

    return WholesaleOrderPayment(
      orderId: text(order['id']) ?? text(order['reference']),
      reference: text(order['reference']) ?? text(order['order_number']),
      redirectUrl: text(json['redirect_url']) ?? text(data['redirect_url']),
      message: text(json['message']),
      paymentState: text(order['payment_state']) ?? text(order['payment_status']),
      canPay: can['pay'] == true,
    );
  }

  bool get isPaid => PaymentStatus.fromBackend(paymentState) == PaymentStatus.paid;

  /// This answer with [id] as its order when the answer did not name one
  /// (the caller already knows which order it paid).
  WholesaleOrderPayment withOrderId(String id) => orderId != null
      ? this
      : WholesaleOrderPayment(
          orderId: id,
          reference: reference,
          redirectUrl: redirectUrl,
          message: message,
          paymentState: paymentState,
          canPay: canPay,
        );

  /// [redirectUrl] is a web page that can be opened in the payment view.
  bool get hasGatewayPage {
    final uri = Uri.tryParse(redirectUrl ?? '');
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
  }
}

/// `outcome` of `POST /wholesale/orders/{order}/payment/return` (and of the
/// `failed` / `cancelled` reports).
enum WholesalePaymentOutcome {
  paid,

  /// Paid but held for review.
  held,

  /// The gateway and the server disagree; staff reconcile it.
  reconciling,

  /// The gateway has not answered yet: ask again shortly.
  checking,
  failed,
  cancelled,
  unknown;

  static WholesalePaymentOutcome fromBackend(String? raw) => switch ((raw ?? '').toLowerCase().trim()) {
        'paid' => paid,
        'held' => held,
        'reconciling' => reconciling,
        'checking' => checking,
        'failed' => failed,
        'cancelled' || 'canceled' => cancelled,
        _ => unknown,
      };
}

/// The server's answer about an order payment after the gateway page.
class WholesalePaymentResult {
  final WholesalePaymentOutcome outcome;
  final String? message;

  /// The order's payment state, when the answer includes the order.
  final String? paymentState;

  const WholesalePaymentResult({required this.outcome, this.message, this.paymentState});

  factory WholesalePaymentResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map : const {};
    final state = (data['payment_state'] ?? data['payment_status'])?.toString();
    return WholesalePaymentResult(
      outcome: WholesalePaymentOutcome.fromBackend(json['outcome']?.toString()),
      message: json['message']?.toString(),
      paymentState: state,
    );
  }

  /// How the app shows it. Held and reconciling are being handled by the
  /// server, so they read as processing, never as failed.
  PaymentStatus get status => switch (outcome) {
        WholesalePaymentOutcome.paid => PaymentStatus.paid,
        WholesalePaymentOutcome.failed => PaymentStatus.failed,
        WholesalePaymentOutcome.cancelled => PaymentStatus.cancelled,
        WholesalePaymentOutcome.held ||
        WholesalePaymentOutcome.reconciling ||
        WholesalePaymentOutcome.checking =>
          PaymentStatus.processing,
        WholesalePaymentOutcome.unknown => switch (PaymentStatus.fromBackend(paymentState)) {
            PaymentStatus.paid => PaymentStatus.paid,
            _ => PaymentStatus.processing,
          },
      };

  /// Waiting longer will not change the answer. Only `checking` (and an
  /// answer without an outcome) is worth asking again.
  bool get isFinal => switch (outcome) {
        WholesalePaymentOutcome.checking => false,
        WholesalePaymentOutcome.unknown => status == PaymentStatus.paid,
        _ => true,
      };
}
