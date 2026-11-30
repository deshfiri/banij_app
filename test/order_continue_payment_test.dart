import 'package:bbnij/feature/dashboard/model/order_model.dart';
import 'package:bbnij/feature/dashboard/model/wholesale_order_payment_model.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/order/order_continue_payment_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('When to offer "Continue payment"', () {
    OrderItemModel order(Map<String, dynamic> json) => OrderItemModel.fromJson({'id': 'o1', ...json});

    test('the server decides when it says (can.pay)', () {
      expect(order({'payment_state': 'awaiting_payment', 'can': {'pay': true}}).canContinuePayment, isTrue);
      // Payment window closed: the server says no even though it is unpaid.
      expect(order({'payment_state': 'awaiting_payment', 'can': {'pay': false}}).canContinuePayment, isFalse);
      expect(order({'can': {'pay': true}}).canPay, isTrue);
    });

    test('without can.pay: only while the payment has not gone through', () {
      expect(order({'payment_state': 'unpaid'}).canContinuePayment, isTrue);
      expect(order({'payment_state': 'pending'}).canContinuePayment, isTrue);
      expect(order({'payment_state': 'failed'}).canContinuePayment, isTrue);
      expect(order({'payment_state': 'paid'}).canContinuePayment, isFalse);
      expect(order({'payment_state': 'refunded'}).canContinuePayment, isFalse);
      expect(order({'payment_state': 'processing'}).canContinuePayment, isFalse);
      expect(order({}).canContinuePayment, isFalse);
    });
  });

  test('a payment answer without an order id gets the known one', () {
    final answer = WholesaleOrderPayment.fromJson({'redirect_url': 'https://sandbox.sslcommerz.com/x'});
    expect(answer.orderId, isNull);
    expect(answer.withOrderId('o1').orderId, 'o1');
    expect(answer.withOrderId('o1').redirectUrl, 'https://sandbox.sslcommerz.com/x');
    final named = WholesaleOrderPayment.fromJson({'data': {'id': 'o2'}});
    expect(named.withOrderId('o1').orderId, 'o2');
  });

  for (final dark in [false, true]) {
    testWidgets('pay bar fits a small phone and continues (${dark ? 'dark' : 'light'})', (tester) async {
      tester.view.physicalSize = const Size(320, 640) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      var taps = 0;
      await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => GetMaterialApp(
          theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
          home: Scaffold(
            bottomNavigationBar: OrderContinuePaymentBar(
              amountText: '৳123,456,789.00',
              isLoading: false,
              onContinue: () => taps++,
            ),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('Continue payment'), findsOneWidget);
      await tester.tap(find.text('Continue payment'));
      expect(taps, 1);
    });
  }
}
