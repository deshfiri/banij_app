import 'dart:convert';

import 'invoice_list_model.dart';

class InvoiceDetailModel {
  final String? id;
  final String? number;
  final String? purpose;
  final String? purposeLabel;
  final String? customerName;
  final InvoiceTotalModel? total;
  final String? issuedAt;
  final String? dueAt;
  final bool? isPaid;
  final String? paymentReference;
  final String? paymentStatus;
  final String? paidAt;
  final List<InvoiceDetailLineModel> items;

  /// Before tax (`subtotal`).
  final InvoiceTotalModel? subtotal;

  /// Tax per rate (`tax`), each with its taxable `net`.
  final List<InvoiceTaxLineModel> taxes;

  /// Reference of the wholesale order the invoice records, if any.
  final String? orderReference;

  const InvoiceDetailModel({
    this.id,
    this.number,
    this.purpose,
    this.purposeLabel,
    this.customerName,
    this.total,
    this.issuedAt,
    this.dueAt,
    this.isPaid,
    this.paymentReference,
    this.paymentStatus,
    this.paidAt,
    this.items = const [],
    this.subtotal,
    this.taxes = const [],
    this.orderReference,
  });

  factory InvoiceDetailModel.fromJson(dynamic input) {
    final root = _jsonMap(input);
    final data = _detailMap(root);
    final rawAmount = data['total'] ?? data['amount'];
    final rawItems = data['lines'] ??
        data['items'] ??
        data['line_items'] ??
        data['invoice_items'];
    final rawTax = data['tax'] ?? data['taxes'];
    final rawOrder = data['order'];
    if (rawItems != null && rawItems is! List) {
      throw const FormatException('Invoice detail items must be a list');
    }

    return InvoiceDetailModel(
      id: data['id']?.toString(),
      number: (data['number'] ?? data['invoice_no'])?.toString(),
      purpose: data['purpose']?.toString(),
      purposeLabel: data['purpose_label']?.toString(),
      customerName: _customerName(
        data['customer'] ??
            data['client'] ??
            data['client_name'] ??
            data['customer_name'],
      ),
      total: rawAmount == null ? null : InvoiceTotalModel.fromJson(rawAmount),
      issuedAt: (data['issued_at'] ?? data['date'])?.toString(),
      dueAt: (data['due_at'] ?? data['due_date'])?.toString(),
      isPaid: _parseBool(data['is_paid']),
      paymentReference: data['payment_reference']?.toString(),
      paymentStatus: (data['payment_status'] ?? data['status'])?.toString(),
      paidAt: data['paid_at']?.toString(),
      items: rawItems == null
          ? const []
          : (rawItems as List)
                .map<InvoiceDetailLineModel>(InvoiceDetailLineModel.fromJson)
                .toList(),
      subtotal: data['subtotal'] == null
          ? null
          : InvoiceTotalModel.fromJson(data['subtotal']),
      taxes: switch (rawTax) {
        List list => list.whereType<Map>().map(InvoiceTaxLineModel.fromJson).toList(),
        Map map => [InvoiceTaxLineModel.fromJson(map)],
        _ => const [],
      },
      orderReference: rawOrder is Map
          ? (rawOrder['reference'] ?? rawOrder['number'] ?? rawOrder['id'])?.toString()
          : rawOrder?.toString(),
    );
  }

  InvoiceDetailModel withListSummary(InvoiceItemModel summary) {
    return InvoiceDetailModel(
      id: id ?? summary.id,
      number: number ?? summary.number,
      purpose: purpose ?? summary.purpose,
      purposeLabel: purposeLabel ?? summary.purposeLabel,
      customerName: customerName,
      total: total ?? summary.total,
      issuedAt: issuedAt ?? summary.issuedAt,
      dueAt: dueAt,
      isPaid: isPaid ?? summary.isPaid,
      paymentReference: paymentReference ?? summary.paymentReference,
      paymentStatus: paymentStatus ?? summary.paymentStatus,
      paidAt: paidAt ?? summary.paidAt,
      items: items,
      subtotal: subtotal,
      taxes: taxes,
      orderReference: orderReference,
    );
  }

  String get displayNumber => _nonEmpty(number) ?? id ?? 'Invoice';

  String get displayPurpose =>
      _nonEmpty(purposeLabel) ?? _nonEmpty(purpose) ?? '—';

  String get displayTotal {
    final formatted = _nonEmpty(total?.formatted);
    if (formatted != null) return formatted;
    final amount = _nonEmpty(total?.amount);
    if (amount == null) return '—';
    if (total?.currency == 'BDT') return '৳$amount';
    final currency = _nonEmpty(total?.currency);
    return currency == null ? amount : '$currency $amount';
  }

  String get displayStatus {
    final status = _nonEmpty(paymentStatus);
    if (status != null) return status;
    if (isPaid == true) return 'Paid';
    if (isPaid == false) return 'Pending';
    return 'Unknown';
  }

  String get displayCustomer => _nonEmpty(customerName) ?? '—';
  String get issuedDateLabel => formatFinanceDate(issuedAt);
  String get dueDateLabel => formatFinanceDate(dueAt);
  String get paidDateLabel => formatFinanceDate(paidAt);
  String get displayPaymentReference => _nonEmpty(paymentReference) ?? '—';

  String get displaySubtotal => _moneyDisplay(subtotal) ?? '—';

  /// Currency code of the total (BDT when unknown).
  String get currency => _nonEmpty(total?.currency) ?? 'BDT';

  /// Zero in the invoice's currency ("৳0.00"), for "Balance due".
  String get zeroAmountText => currency == 'BDT' ? '৳0.00' : '$currency 0.00';

  /// The total in English words, South Asian style ("One Lakh Twenty
  /// Thousand Taka Only"). Null when the amount is unknown or not in Taka.
  String? get amountInWords {
    if (currency != 'BDT') return null;
    final raw = _nonEmpty(total?.amount) ?? _nonEmpty(total?.formatted);
    // "13,708.00" / "৳13,708.00" → 13708.00
    final value = double.tryParse(raw?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '');
    if (value == null || value < 0) return null;
    var taka = value.floor();
    var poisha = ((value - taka) * 100).round();
    if (poisha == 100) {
      taka++;
      poisha = 0;
    }
    final words = '${numberToWords(taka)} Taka';
    return poisha > 0 ? '$words and ${numberToWords(poisha)} Poisha Only' : '$words Only';
  }

  /// [n] in English words with crore / lakh / thousand ("1,50,000" →
  /// "One Lakh Fifty Thousand").
  static String numberToWords(int n) {
    if (n == 0) return 'Zero';
    const ones = [
      '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten',
      'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen',
    ];
    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];
    String below100(int v) {
      if (v < 20) return ones[v];
      final unit = v % 10;
      return unit == 0 ? tens[v ~/ 10] : '${tens[v ~/ 10]}-${ones[unit]}';
    }

    String below1000(int v) {
      final hundred = v ~/ 100;
      final rest = v % 100;
      return [
        if (hundred > 0) '${ones[hundred]} Hundred',
        if (rest > 0) below100(rest),
      ].join(' ');
    }

    final crore = n ~/ 10000000;
    final lakh = (n % 10000000) ~/ 100000;
    final thousand = (n % 100000) ~/ 1000;
    final rest = n % 1000;
    return [
      if (crore > 0) '${numberToWords(crore)} Crore',
      if (lakh > 0) '${below100(lakh)} Lakh',
      if (thousand > 0) '${below100(thousand)} Thousand',
      if (rest > 0) below1000(rest),
    ].join(' ');
  }
}

/// One tax rate on the invoice: its label, rate, taxable net and amount.
class InvoiceTaxLineModel {
  final String? label;
  final String? rate;
  final String? net;
  final String? amount;

  const InvoiceTaxLineModel({this.label, this.rate, this.net, this.amount});

  factory InvoiceTaxLineModel.fromJson(Map json) => InvoiceTaxLineModel(
        label: (json['label'] ?? json['name'])?.toString(),
        rate: (json['rate'] ?? json['percentage'] ?? json['percent'])?.toString(),
        net: _moneyText(json['net'] ?? json['taxable']),
        amount: _moneyText(json['amount'] ?? json['tax'] ?? json['total']),
      );

  /// "VAT 15%" / "Tax 5%" / the label alone.
  String get displayLabel {
    final name = _nonEmpty(label) ?? 'VAT';
    final r = _nonEmpty(rate);
    if (r == null || name.contains('%')) return name;
    final number = double.tryParse(r.replaceAll('%', ''));
    final rateText = number == null
        ? r
        : (number == number.roundToDouble() ? number.toStringAsFixed(0) : number.toString());
    return '$name ${rateText.endsWith('%') ? rateText : '$rateText%'}';
  }
}

class InvoiceDetailLineModel {
  final String? description;
  final String? quantity;
  final String? rate;
  final String? amount;

  /// A discount line (`is_deduction`): shown as money taken off.
  final bool isDeduction;

  const InvoiceDetailLineModel({
    this.description,
    this.quantity,
    this.rate,
    this.amount,
    this.isDeduction = false,
  });

  factory InvoiceDetailLineModel.fromJson(dynamic input) {
    if (input is String || input is num) {
      return InvoiceDetailLineModel(description: input.toString());
    }
    final json = _jsonMap(input);
    return InvoiceDetailLineModel(
      description: (json['description'] ??
              json['label'] ??
              json['name'] ??
              json['title'] ??
              json['item'])
          ?.toString(),
      quantity: (json['quantity'] ?? json['qty'])?.toString(),
      rate: _moneyText(json['rate'] ?? json['unit_price'] ?? json['price']),
      amount: _moneyText(json['amount'] ?? json['total'] ?? json['line_total']),
      isDeduction: _parseBool(json['is_deduction']) ?? false,
    );
  }
}

Map<String, dynamic> _detailMap(Map<String, dynamic> root) {
  const detailKeys = {
    'id',
    'number',
    'invoice_no',
    'total',
    'amount',
    'issued_at',
    'date',
    'payment_status',
    'status',
    'items',
    'line_items',
  };
  if (root.keys.any(detailKeys.contains)) return root;

  for (final key in ['data', 'invoice_detail', 'invoice']) {
    final value = root[key];
    if (value is Map) {
      final nested = _jsonMap(value);
      if (nested.keys.any(detailKeys.contains)) return nested;
      if (nested.keys.any(
        (key) => ['data', 'invoice_detail', 'invoice'].contains(key),
      )) {
        return _detailMap(nested);
      }
    }
  }
  throw const FormatException('Invoice detail response is missing its detail');
}

String? _customerName(dynamic value) {
  if (value is Map) {
    final json = _jsonMap(value);
    return (json['name'] ??
            json['company_name'] ??
            json['business_name'] ??
            json['client_name'])
        ?.toString();
  }
  return value?.toString();
}

String? _moneyText(dynamic value) {
  if (value is Map) {
    return value['formatted']?.toString() ?? value['amount']?.toString();
  }
  return value?.toString();
}

String? _moneyDisplay(InvoiceTotalModel? money) {
  if (money == null) return null;
  final formatted = _nonEmpty(money.formatted);
  if (formatted != null) return formatted;
  final amount = _nonEmpty(money.amount);
  if (amount == null) return null;
  final currency = _nonEmpty(money.currency);
  if (currency == null || currency == 'BDT') return '৳$amount';
  return '$currency $amount';
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

Map<String, dynamic> _jsonMap(dynamic input) {
  final decoded = input is String ? json.decode(input) : input;
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is Map) {
    return decoded.map((key, value) => MapEntry(key.toString(), value));
  }
  throw const FormatException(
    'Expected an object in the invoice detail response',
  );
}

bool? _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  return switch (value?.toString().toLowerCase()) {
    'true' || '1' || 'yes' => true,
    'false' || '0' || 'no' => false,
    _ => null,
  };
}
