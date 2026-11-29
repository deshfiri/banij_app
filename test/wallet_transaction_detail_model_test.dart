import 'package:bbnij/feature/dashboard/model/wholesale_cart_model.dart';
import 'package:bbnij/feature/finance/model/wallet_transaction_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shape of a real `GET /wallet/transactions/{id}` response.
Map<String, dynamic> response({required bool credit}) => {
      'data': {
        'id': '01M86JV7RCCNM8BN94S1XE6N1A',
        'reference': 'TXN-261124-PR5Z9SJY',
        'type': 'wholesale_order_debit',
        'type_label': 'Wholesale order',
        'direction': credit ? 'credit' : 'debit',
        'description': 'Wholesale order ORD-261124-J8WPF6FT',
        'source': 'order',
        'amount': {'amount': '1250.00', 'currency': 'BDT', 'formatted': '৳1,250.00'},
        'balance_after': {'amount': '97650.00', 'currency': 'BDT', 'formatted': '৳97,650.00'},
        'status': 'settled',
        'status_label': 'Settled',
        'status_tone': 'success',
        'is_correction': false,
        'reason': null,
        'at': '2026-11-24T16:50:23+06:00',
        'payment_reference': 'PAY-261124-FBE2V4KC',
        'entries': [
          {
            'reference': 'TXN-261124-DGXV2K5F',
            'balance_type': 'platform_credit',
            'balance_type_label': 'Platform credit',
            'debit': {'amount': credit ? '0.00' : '1250.00', 'formatted': credit ? '৳0.00' : '৳1,250.00'},
            'credit': {'amount': credit ? '1250.00' : '0.00', 'formatted': credit ? '৳1,250.00' : '৳0.00'},
            'balance_before': {'amount': '98900.00', 'formatted': '৳98,900.00'},
            'balance_after': {'amount': '97650.00', 'formatted': '৳97,650.00'},
            'at': '2026-11-24T16:50:23+06:00',
          },
        ],
      },
    };

void main() {
  test('parses the movement, payment reference and ledger entries', () {
    final detail = WalletTransactionDetailModel.fromJson(response(credit: false));
    final tx = detail.transaction!;
    expect(tx.reference, 'TXN-261124-PR5Z9SJY');
    expect(tx.typeLabel, 'Wholesale order');
    expect(tx.statusLabel, 'Settled');
    expect(detail.paymentReference, 'PAY-261124-FBE2V4KC');
    expect(detail.entries, hasLength(1));

    final entry = detail.entries.single;
    expect(entry.reference, 'TXN-261124-DGXV2K5F');
    expect(entry.accountLabel, 'Platform credit');
    expect(entry.balanceBefore?.formatted, '৳98,900.00');
    expect(entry.balanceAfter?.formatted, '৳97,650.00');
  });

  test('a debit entry (credit side 0.00) is money out', () {
    final entry = WalletTransactionDetailModel.fromJson(response(credit: false)).entries.single;
    expect(entry.resolvedDirection, 'debit');
    expect(
      WalletAmountFormat.signed(direction: entry.resolvedDirection, credit: entry.credit, debit: entry.debit),
      '−৳1,250.00',
    );
  });

  test('a credit entry (debit side 0.00) is money in', () {
    final entry = WalletTransactionDetailModel.fromJson(response(credit: true)).entries.single;
    expect(entry.resolvedDirection, 'credit');
    expect(
      WalletAmountFormat.signed(direction: entry.resolvedDirection, credit: entry.credit, debit: entry.debit),
      '+৳1,250.00',
    );
  });

  test('an already-signed amount is not signed twice', () {
    expect(WalletAmountFormat.signed(direction: 'debit', amount: WholesalePrice(formatted: '-৳1,250.00')), '-৳1,250.00');
    expect(WalletAmountFormat.signed(direction: 'credit', amount: WholesalePrice(formatted: '+৳500.00')), '+৳500.00');
    expect(WalletAmountFormat.signed(direction: 'debit'), '−৳0.00');
  });

  test('empty or malformed responses do not throw', () {
    expect(WalletTransactionDetailModel.fromJson(null).isEmpty, isTrue);
    expect(WalletTransactionDetailModel.fromJson({'data': 'oops'}).isEmpty, isTrue);
    expect(WalletTransactionDetailModel.fromJson(<String, dynamic>{}).isEmpty, isTrue);
  });
}
