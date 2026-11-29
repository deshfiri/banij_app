import 'package:bbnij/feature/dashboard/data/wholesale_order_payment_api.dart';
import 'package:bbnij/feature/dashboard/model/payment_status.dart';
import 'package:bbnij/feature/dashboard/model/wholesale_order_payment_model.dart';
import 'package:bbnij/feature/dashboard/presentation/payment/payment_checker.dart';
import 'package:bbnij/feature/dashboard/presentation/payment/payment_processing_screen.dart';
import 'package:bbnij/feature/dashboard/presentation/payment/payment_result_screen.dart';
import 'package:bbnij/feature/dashboard/presentation/sslcommerz_payment_screen.dart';
import 'package:bbnij/feature/finance/model/wallet_top_up_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount) => {'amount': amount, 'currency': 'BDT', 'formatted': '৳$amount'};

/// Answers [first], then each of [polls] in turn (the last one repeats).
class FakeChecker implements PaymentChecker {
  final PaymentCheck? firstAnswer;
  final List<PaymentCheck?> polls;
  GatewayOutcome? hint;
  int pollCount = 0;

  FakeChecker(this.firstAnswer, this.polls);

  @override
  Future<PaymentCheck?> first(GatewayOutcome hint) async {
    this.hint = hint;
    return firstAnswer;
  }

  @override
  Future<PaymentCheck?> poll() async => polls[(pollCount++).clamp(0, polls.length - 1)];
}

void main() {
  group('Wholesale order payment', () {
    test('placed order with a gateway page', () {
      final order = WholesaleOrderPayment.fromJson({
        'data': {'id': '01JORDER', 'reference': 'WO-0042', 'payment_state': 'awaiting_payment'},
        'can': {'pay': true, 'cancel': true},
        'redirect_url': 'https://sandbox.sslcommerz.com/EasyCheckOut/abc',
        'message': null,
      });
      expect(order.orderId, '01JORDER');
      expect(order.reference, 'WO-0042');
      expect(order.hasGatewayPage, isTrue);
      expect(order.isPaid, isFalse);
      expect(order.canPay, isTrue);
      expect(order.message, isNull);
    });

    test('paid from the wallet: no page, already paid', () {
      final order = WholesaleOrderPayment.fromJson({
        'data': {'id': '01JORDER', 'payment_state': 'paid'},
        'redirect_url': null,
      });
      expect(order.hasGatewayPage, isFalse);
      expect(order.isPaid, isTrue);
    });

    test('gateway could not be opened: placed, unpaid, with the reason', () {
      final order = WholesaleOrderPayment.fromJson({
        'data': {'id': '01JORDER', 'payment_state': 'awaiting_payment'},
        'redirect_url': null,
        'message': 'The gateway is unavailable.',
      });
      expect(order.hasGatewayPage, isFalse);
      expect(order.isPaid, isFalse);
      expect(order.message, 'The gateway is unavailable.');
    });

    test('a non-web redirect is never opened', () {
      expect(WholesaleOrderPayment.fromJson({'redirect_url': 'javascript:alert(1)'}).hasGatewayPage, isFalse);
    });

    test('return outcomes map to what the app shows', () {
      WholesalePaymentResult r(String outcome) => WholesalePaymentResult.fromJson({'outcome': outcome, 'message': ''});
      expect((r('paid').status, r('paid').isFinal), (PaymentStatus.paid, true));
      expect((r('failed').status, r('failed').isFinal), (PaymentStatus.failed, true));
      // Held and reconciling are handled on the server: never "failed".
      expect((r('held').status, r('held').isFinal), (PaymentStatus.processing, true));
      expect((r('reconciling').status, r('reconciling').isFinal), (PaymentStatus.processing, true));
      // Checking: ask again.
      expect((r('checking').status, r('checking').isFinal), (PaymentStatus.processing, false));
    });

    test('held gets an explanation when the server sends none', () {
      final check = PaymentCheck.fromWholesale(WholesalePaymentResult.fromJson({'outcome': 'held'}));
      expect(check.message, contains('reviewed'));
      expect(check.rawStatus, 'held');
    });

    test('error messages: field error, then message, then known codes', () {
      expect(
        WholesaleOrderPaymentApi.errorMessageOf(422, {
          'message': 'The given data was invalid.',
          'errors': {
            'payment_method': ['The wallet cannot cover this order.'],
          },
        }),
        'The wallet cannot cover this order.',
      );
      expect(WholesaleOrderPaymentApi.errorMessageOf(503, {'message': 'gateway_unavailable'}), contains('unavailable'));
      expect(WholesaleOrderPaymentApi.errorMessageOf(503, null), contains('unavailable'));
      expect(WholesaleOrderPaymentApi.errorMessageOf(403, {'code': 'wholesale_not_allowed'}), contains('wholesale'));
    });
  });

  group('Wallet top-up', () {
    final options = WalletTopUpOptions.fromJson({
      'minimum': money('100.00'),
      'suggested': money('750.00'),
      'gateways': [
        {
          'value': 'sslcommerz',
          'label': 'SSLCommerz',
          'conversion_notice': {'message': 'Charged in BDT.'},
        },
      ],
    });

    test('reads minimum, suggested and gateways', () {
      expect(options.minimum!.amount, 100);
      expect(options.suggested!.display, '৳750.00');
      expect(options.gateways.single.value, 'sslcommerz');
      expect(options.gateways.single.conversionNotice, 'Charged in BDT.');
    });

    test('amount rules: two decimals at most, positive, not below the minimum', () {
      expect(options.amountProblem('250'), isNull);
      expect(options.amountProblem('250.5'), isNull);
      expect(options.amountProblem('100.00'), isNull);
      expect(options.amountProblem('99.99'), contains('minimum'));
      expect(options.amountProblem('100.555'), isNotNull);
      expect(options.amountProblem('abc'), isNotNull);
      expect(options.amountProblem('-5'), isNotNull);
      expect(const WalletTopUpOptions().amountProblem('0'), contains('above zero'));
    });

    test('top-up answer: redirect_url, payment and plan', () {
      final res = WalletTopUpModel.fromJson({
        'redirect_url': 'https://sandbox.sslcommerz.com/EasyCheckOut/xyz',
        'payment': {'id': 'p1', 'status': 'initiated'},
        'plan': {'spendable': money('750.00')},
      });
      expect(res.hasGatewayPage, isTrue);
      expect(res.payment!['id'], 'p1');
      expect(res.plan, isNotNull);
    });
  });

  group('SSLCommerz sandbox', () {
    test('sandbox pages are recognised; live pages are not', () {
      expect(GatewayReturnDetector.isSandboxHost('sandbox.sslcommerz.com'), isTrue);
      expect(GatewayReturnDetector.isSandboxHost('securepay.sslcommerz.com'), isFalse);
      expect(GatewayReturnDetector.isSandboxHost('sandbox.example.com'), isFalse);
    });

    test('a redirect through the shop to the sandbox switches test mode on', () {
      final detector = GatewayReturnDetector(
        paymentUrl: 'https://staging.deshfiri.com/payments/abc/redirect',
        apiBaseUrl: 'https://staging.deshfiri.com/api/mobile/v1',
      );
      expect(detector.isSandbox, isFalse);
      expect(detector.check('https://sandbox.sslcommerz.com/EasyCheckOut/abc'), isNull);
      expect(detector.isSandbox, isTrue);
      // Back on the shop after the sandbox: the return page.
      expect(detector.check('https://staging.deshfiri.com/payments/abc/success'), GatewayOutcome.success);
    });

    test('a sandbox payment link is test mode from the start', () {
      expect(GatewayReturnDetector(paymentUrl: 'https://sandbox.sslcommerz.com/EasyCheckOut/abc').isSandbox, isTrue);
    });
  });

  group('PaymentProcessingScreen with a checker', () {
    Future<PaymentResultData?> run(WidgetTester tester, FakeChecker checker, GatewayOutcome outcome) async {
      PaymentResultData? result;
      await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => GetMaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async =>
                    result = await PaymentProcessingScreen.open(context, checker: checker, gatewayOutcome: outcome),
                child: const Text('pay'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('pay'));
      await tester.pump();
      await tester.pump();
      // Polls every 4 s; give it a few rounds.
      for (var i = 0; i < 4 && result == null; i++) {
        await tester.pump(const Duration(seconds: 5));
      }
      await tester.pump(const Duration(seconds: 1));
      return result;
    }

    testWidgets('keeps asking while checking, then finishes as paid', (tester) async {
      final checker = FakeChecker(
        const PaymentCheck(status: PaymentStatus.processing, isFinal: false, rawStatus: 'checking'),
        [
          const PaymentCheck(status: PaymentStatus.processing, isFinal: false, rawStatus: 'checking'),
          const PaymentCheck(status: PaymentStatus.paid, isFinal: true, rawStatus: 'paid'),
        ],
      );
      final result = await run(tester, checker, GatewayOutcome.success);
      expect(checker.hint, GatewayOutcome.success);
      expect(checker.pollCount, greaterThanOrEqualTo(2));
      expect(result?.status, PaymentStatus.paid);
    });

    testWidgets('a final first answer finishes at once (e.g. held for review)', (tester) async {
      final checker = FakeChecker(
        const PaymentCheck(status: PaymentStatus.processing, isFinal: true, rawStatus: 'held', message: 'Reviewing'),
        const [null],
      );
      final result = await run(tester, checker, GatewayOutcome.unknown);
      expect(checker.pollCount, 0);
      expect(result?.status, PaymentStatus.processing);
      expect(result?.message, 'Reviewing');
    });

    testWidgets('cancelled on the gateway and not paid: cancelled', (tester) async {
      final checker = FakeChecker(
        const PaymentCheck(status: PaymentStatus.initiated, isFinal: false),
        const [null],
      );
      final result = await run(tester, checker, GatewayOutcome.cancelled);
      expect(checker.hint, GatewayOutcome.cancelled);
      expect(result?.status, PaymentStatus.cancelled);
    });
  });
}
