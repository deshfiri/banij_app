import 'dart:convert';

import '../../dashboard/model/wholesale_cart_model.dart';
import 'wallet_transaction_model.dart';

/// Response of `GET /wallet/transactions/{id}`: one wallet movement, the
/// payment it belongs to and the ledger entries written for it.
///
/// The movement fields are the same as a statement row, so they are parsed
/// with [WalletTransactionItemModel]. Accepts the payload at the top level or
/// under `data`.
class WalletTransactionDetailModel {
  final WalletTransactionItemModel? transaction;

  /// Reference of the payment behind this movement (`PAY-…`), if any.
  final String? paymentReference;

  /// Ledger entries, oldest first as the API sends them. Entries are never
  /// edited; a correction is a new entry pointing at the original.
  final List<WalletLedgerEntryModel> entries;

  const WalletTransactionDetailModel({this.transaction, this.paymentReference, this.entries = const []});

  factory WalletTransactionDetailModel.fromRawJson(String str) =>
      WalletTransactionDetailModel.fromJson(json.decode(str));

  factory WalletTransactionDetailModel.fromJson(dynamic input) {
    final root = _map(input);
    // `data` when present (a non-object `data` means no transaction),
    // otherwise the payload itself.
    final data = root.containsKey('data') ? _map(root['data']) : root;
    if (data.isEmpty) return const WalletTransactionDetailModel();

    final payment = data['payment'];
    final rawEntries = data['entries'] ?? data['ledger_entries'] ?? data['ledger'] ?? data['lines'];

    return WalletTransactionDetailModel(
      transaction: WalletTransactionItemModel.fromJson(data),
      paymentReference: _text(data['payment_reference']) ??
          _text(data['payment_ref']) ??
          (payment is Map ? _text(payment['reference']) : _text(payment)),
      entries: rawEntries is List
          ? [
              for (final entry in rawEntries)
                if (entry is Map) WalletLedgerEntryModel.fromJson(_map(entry)),
            ]
          : const [],
    );
  }

  bool get isEmpty => transaction == null;
}

/// One ledger line: its reference, when it was written, which balance it
/// touched (`balance_type_label`: "Platform credit", "Withdrawable"…), the
/// debit or credit and the balance before / after it.
///
/// The API sends both `debit` and `credit` with the unused side at 0.00 and
/// no `direction`, so [resolvedDirection] works it out from the amounts.
class WalletLedgerEntryModel {
  final String? reference;
  final String? at;
  final String? accountLabel;
  final String? direction;
  final WholesalePrice? amount;
  final WholesalePrice? debit;
  final WholesalePrice? credit;
  final WholesalePrice? balanceBefore;
  final WholesalePrice? balanceAfter;
  final bool isCorrection;

  /// Reference of the entry this one corrects, for corrections.
  final String? correctsReference;

  const WalletLedgerEntryModel({
    this.reference,
    this.at,
    this.accountLabel,
    this.direction,
    this.amount,
    this.debit,
    this.credit,
    this.balanceBefore,
    this.balanceAfter,
    this.isCorrection = false,
    this.correctsReference,
  });

  /// "credit" / "debit": the API's direction when sent, else whichever of
  /// credit / debit is non-zero.
  String get resolvedDirection {
    if (direction != null) return direction!;
    final debited = _amount(debit);
    final credited = _amount(credit);
    if (credited > 0 && debited <= 0) return 'credit';
    return 'debit';
  }

  static double _amount(WholesalePrice? price) =>
      double.tryParse((price?.amount ?? price?.formatted ?? '').replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

  factory WalletLedgerEntryModel.fromJson(Map<String, dynamic> json) {
    final account = json['account'] ?? json['bucket'];
    return WalletLedgerEntryModel(
      reference: _text(json['reference']) ?? _text(json['entry_reference']) ?? _text(json['id']),
      at: _text(json['at']) ?? _text(json['created_at']),
      accountLabel: _text(json['balance_type_label']) ??
          _text(json['account_label']) ??
          _text(json['bucket_label']) ??
          _text(json['source_label']) ??
          (account is Map ? _text(account['label']) ?? _text(account['name']) : _text(account)) ??
          _text(json['balance_type']) ??
          _text(json['source']),
      direction: _text(json['direction']),
      amount: _price(json['amount']),
      debit: _price(json['debit']),
      credit: _price(json['credit']),
      balanceBefore: _price(json['balance_before']),
      balanceAfter: _price(json['balance_after']),
      isCorrection: json['is_correction'] == true,
      correctsReference: _text(json['corrects']) ?? _text(json['corrects_reference']) ?? _text(json['reverses']),
    );
  }
}

/// Signed display amount ("+৳5,000.00" / "−৳1,250.00") shared by the
/// statement and the details screen. Uses [amount] when the API sends it,
/// else the credit / debit side, and adds the sign when it is missing.
abstract final class WalletAmountFormat {
  static bool isCredit(String? direction) => direction?.toLowerCase() == 'credit';

  static String signed({
    required String? direction,
    WholesalePrice? amount,
    WholesalePrice? credit,
    WholesalePrice? debit,
  }) {
    final credited = isCredit(direction);
    final raw = amount?.formatted ?? (credited ? credit?.formatted : debit?.formatted) ?? '৳0.00';
    if (raw.startsWith('+') || raw.startsWith('-') || raw.startsWith('−')) return raw;
    return '${credited ? '+' : '−'}$raw';
  }
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
  if (value is String && value.trim().startsWith('{')) {
    try {
      return _map(json.decode(value));
    } catch (_) {}
  }
  return const {};
}

String? _text(dynamic value) {
  if (value == null || value is Map || value is List) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

WholesalePrice? _price(dynamic value) {
  if (value is Map) return WholesalePrice.fromJson(_map(value));
  final text = _text(value);
  return text == null ? null : WholesalePrice(formatted: text.startsWith('৳') ? text : '৳$text');
}
