import 'package:bbnij/feature/business/model/supplier_payable_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses supplier payables list, statuses, and pagination metadata', () {
    final response = SupplierPayablesPageModel.fromJson({
      'data': [
        {
          'id': 'payable-1',
          'reference': 'PAY-001',
          'order_reference': 'ORD-001',
          'product_name': 'Cotton Shirt',
          'variant_label': 'Blue / M',
          'quantity': 2,
          'net_amount': {
            'amount': '180.00',
            'currency': 'BDT',
            'formatted': '৳180.00',
          },
          'status': 'eligible',
          'status_label': 'Eligible',
          'status_tone': 'success',
        },
      ],
      'links': {'next': 'https://example.test/supplier/payables?page=2'},
      'meta': {'current_page': 1, 'last_page': 2},
      'statuses': [
        {'value': 'eligible', 'label': 'Eligible'},
      ],
    });

    expect(response.items.single.id, 'payable-1');
    expect(response.items.single.netAmount?.display, '৳180.00');
    expect(response.items.single.quantity, 2);
    expect(response.statuses.single.value, 'eligible');
    expect(response.hasMore, isTrue);
  });

  test('parses payable detail reversals and status history', () {
    final payable = SupplierPayableModel.fromJson({
      'id': 'payable-2',
      'reference': 'PAY-002',
      'status': 'settled',
      'status_label': 'Settled',
      'settlement_reference': 'WALLET-002',
      'reversals': [
        {
          'quantity': 1,
          'amount': {
            'amount': '45.00',
            'currency': 'BDT',
            'formatted': '৳45.00',
          },
          'reason': 'Returned item',
          'wallet_reference': 'REV-002',
          'created_at': '2026-01-01T10:00:00Z',
        },
      ],
      'history': [
        {
          'previous_status': 'eligible',
          'new_status': 'settled',
          'reason': 'Settlement complete',
          'changed_at': '2026-01-02T10:00:00Z',
        },
      ],
    });

    expect(payable.statusLabel, 'Settled');
    expect(payable.settlementReference, 'WALLET-002');
    expect(payable.reversals.single.amount?.amount, 45);
    expect(payable.reversals.single.walletReference, 'REV-002');
    expect(payable.history.single.previousStatus, 'eligible');
    expect(payable.history.single.newStatus, 'settled');
  });
}
