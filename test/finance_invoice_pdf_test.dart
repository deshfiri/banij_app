import 'package:bbnij/feature/finance/data/invoice_pdf_service.dart';
import 'package:bbnij/feature/finance/model/invoice_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> money(String amount) => {'amount': amount, 'currency': 'BDT', 'formatted': '৳$amount'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generates a PDF from invoice detail data', () async {
    final invoice = InvoiceDetailModel.fromJson({
      'data': {
        'id': '01M7PXDRYAF3DFZHTQB7NPJ2PN',
        'number': 'INV-2026-000001',
        'purpose_label': 'Wholesale order',
        'total': {
          'amount': '150.00',
          'currency': 'BDT',
          'formatted': '৳150.00',
        },
        'issued_at': '2026-11-18T14:47:25+06:00',
        'is_paid': true,
        'payment_status': 'Paid',
        'items': [
          {
            'description': 'Wholesale supply',
            'quantity': 2,
            'rate': '৳75.00',
            'amount': '৳150.00',
          },
        ],
      },
    });

    final bytes = await InvoicePdfService.generate(invoice);

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(InvoicePdfService.fileName(invoice), 'Invoice_INV-2026-000001.pdf');
  });

  group('GET /invoices/{invoice} detail', () {
    final invoice = InvoiceDetailModel.fromJson({
      'data': {
        'id': 'inv1',
        'number': 'INV-2026-000128',
        'subtotal': money('12400.00'),
        'total': money('13708.00'),
        'is_paid': false,
        'payment_status': 'Pending',
        'order': {'id': 'o1', 'reference': 'WO-0042'},
        'lines': [
          {'description': 'Basmati Rice 25kg', 'quantity': 4, 'unit_price': money('2100.00'), 'amount': money('8400.00')},
          {'label': 'Coupon WELCOME10', 'quantity': 1, 'amount': money('400.00'), 'is_deduction': true},
        ],
        'tax': [
          {'label': 'VAT', 'rate': '15.00', 'net': money('12400.00'), 'amount': money('1860.00')},
        ],
      },
    });

    test('reads lines (with discounts), subtotal, tax and the order', () {
      expect(invoice.items, hasLength(2));
      expect(invoice.items.first.rate, '৳2100.00');
      expect(invoice.items.last.description, 'Coupon WELCOME10');
      expect(invoice.items.last.isDeduction, isTrue);
      expect(invoice.displaySubtotal, '৳12400.00');
      expect(invoice.taxes.single.displayLabel, 'VAT 15%');
      expect(invoice.taxes.single.net, '৳12400.00');
      expect(invoice.orderReference, 'WO-0042');
      expect(invoice.zeroAmountText, '৳0.00');
    });

    test('an unpaid invoice with lines, tax and a discount renders', () async {
      final bytes = await InvoicePdfService.generate(invoice);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('an invoice without lines still renders', () async {
      final bare = InvoiceDetailModel.fromJson({
        'data': {'number': 'INV-1', 'total': money('1500.00'), 'is_paid': false},
      });
      final bytes = await InvoicePdfService.generate(bare);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });

  group('Amount in words (crore / lakh)', () {
    String? words(String amount, {String currency = 'BDT'}) => InvoiceDetailModel(
          total: InvoiceDetailModel.fromJson({
            'data': {
              'number': 'x',
              'total': {'amount': amount, 'currency': currency},
            },
          }).total,
        ).amountInWords;

    test('whole and fractional Taka', () {
      expect(words('150.00'), 'One Hundred Fifty Taka Only');
      expect(words('1500'), 'One Thousand Five Hundred Taka Only');
      expect(words('45000.50'), 'Forty-Five Thousand Taka and Fifty Poisha Only');
      expect(words('13,708.00'), 'Thirteen Thousand Seven Hundred Eight Taka Only');
      expect(words('0'), 'Zero Taka Only');
    });

    test('South Asian grouping', () {
      expect(words('150000'), 'One Lakh Fifty Thousand Taka Only');
      expect(words('12345678'), 'One Crore Twenty-Three Lakh Forty-Five Thousand Six Hundred Seventy-Eight Taka Only');
    });

    test('rounds poisha and skips other currencies', () {
      expect(words('99.999'), 'One Hundred Taka Only');
      expect(words('10.00', currency: 'USD'), isNull);
    });
  });
}
