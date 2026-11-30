import 'package:bbnij/feature/finance/model/invoice_list_model.dart';
import 'package:bbnij/feature/finance/model/receipt_list_model.dart';
import 'package:bbnij/feature/finance/presentation/widgets/invoices/finance_list_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// The cards from the bug report: a long payment reference next to the
/// issued date, a long status, and large amounts.
final invoices = [
  InvoiceItemModel.fromJson({
    'id': '1',
    'number': 'INV-2026-000012',
    'purpose_label': 'Account activation',
    'total': {'amount': '5000.00', 'currency': 'BDT', 'formatted': '৳5,000.00'},
    'issued_at': '2025-11-20T10:00:00+06:00',
    'is_paid': false,
    'payment_status': 'Initiated',
    'payment_reference': 'PAY-261125-0A1B2C3D4E5F6G',
  }),
  InvoiceItemModel.fromJson({
    'id': '2',
    'number': 'INV-2026-000010-WHOLESALE-LONG-NUMBER',
    'purpose_label': 'Wholesale order for a very long business name that must not overflow',
    'total': {'amount': '123456789.00', 'currency': 'BDT', 'formatted': '৳123,456,789.00'},
    'issued_at': '2025-11-20T10:00:00+06:00',
    'is_paid': true,
    'payment_status': 'Partially refunded',
    'paid_at': '2025-11-25T10:00:00+06:00',
  }),
];

void main() {
  for (final width in [320.0, 360.0]) {
    for (final dark in [false, true]) {
      testWidgets('invoice and receipt cards fit a ${width.toInt()}px phone (${dark ? 'dark' : 'light'})', (tester) async {
        tester.view.physicalSize = Size(width, 900) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => GetMaterialApp(
            theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final invoice in invoices) InvoiceListCard(invoice: invoice),
                  ReceiptListCard(
                    receipt: ReceiptItemModel.fromJson({
                      'receipt_no': 'RCPT-2026-000000000123',
                      'gateway': 'SSLCommerz (Visa ending 4242) — online card payment',
                      'amount': '৳123,456,789.00',
                      'status': 'Verified',
                      'date': '20 Nov 2025, 10:00 AM',
                    }),
                  ),
                ],
              ),
            ),
          ),
        ));
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Payment ref: PAY-261125'), findsOneWidget);
        expect(find.text('INITIATED'), findsOneWidget);
      });
    }
  }
}
