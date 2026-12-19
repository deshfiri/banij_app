import 'dart:convert';

class ReceiptListResponseModel {
  final List<ReceiptItemModel> data;

  const ReceiptListResponseModel({this.data = const []});

  factory ReceiptListResponseModel.fromRawJson(String source) =>
      ReceiptListResponseModel.fromJson(json.decode(source));

  factory ReceiptListResponseModel.fromJson(dynamic input) {
    final json = _jsonMap(input);
    final rawData = json['data'] ?? json['receipts'];
    if (rawData is! List) {
      return const ReceiptListResponseModel(data: []);
    }

    return ReceiptListResponseModel(
      data: rawData
          .map((item) => ReceiptItemModel.fromJson(_jsonMap(item)))
          .toList(),
    );
  }
}

class ReceiptItemModel {
  final String? id;
  final String? receiptNumber;
  final String? paymentReference;
  final String? invoice;
  final String? customer;
  final ReceiptAmountModel? paidAmount;
  final String? paymentMethod;
  final String? paymentMethodLabel;
  final String? transactionId;
  final String? paidAt;
  final String? receivedBy;
  final ReceiptAmountModel? remainingDue;
  final String? status;
  final String? statusLabel;
  final String? statusTone;
  final dynamic isSandbox;

  const ReceiptItemModel({
    this.id,
    this.receiptNumber,
    this.paymentReference,
    this.invoice,
    this.customer,
    this.paidAmount,
    this.paymentMethod,
    this.paymentMethodLabel,
    this.transactionId,
    this.paidAt,
    this.receivedBy,
    this.remainingDue,
    this.status,
    this.statusLabel,
    this.statusTone,
    this.isSandbox,
  });

  factory ReceiptItemModel.fromJson(Map<String, dynamic> json) {
    return ReceiptItemModel(
      id: json['id']?.toString(),
      receiptNumber: json['receipt_number']?.toString() ??
          json['receipt_no']?.toString() ??
          json['number']?.toString(),
      paymentReference: json['payment_reference']?.toString(),
      invoice: json['invoice']?.toString(),
      customer: json['customer']?.toString(),
      paidAmount: json['paid_amount'] != null && json['paid_amount'] is Map<String, dynamic>
          ? ReceiptAmountModel.fromJson(json['paid_amount'])
          : (json['amount'] != null ? _amountObj(json['amount']) : null),
      paymentMethod: json['payment_method']?.toString(),
      paymentMethodLabel: json['payment_method_label']?.toString() ?? json['gateway']?.toString(),
      transactionId: json['transaction_id']?.toString(),
      paidAt: json['paid_at']?.toString() ??
          json['date']?.toString() ??
          json['created_at']?.toString(),
      receivedBy: json['received_by']?.toString(),
      remainingDue: json['remaining_due'] != null && json['remaining_due'] is Map<String, dynamic>
          ? ReceiptAmountModel.fromJson(json['remaining_due'])
          : null,
      status: json['status']?.toString() ?? json['payment_status']?.toString(),
      statusLabel: json['status_label']?.toString(),
      statusTone: json['status_tone']?.toString(),
      isSandbox: json['is_sandbox'],
    );
  }

  static ReceiptAmountModel? _amountObj(dynamic value) {
    if (value is Map<String, dynamic>) return ReceiptAmountModel.fromJson(value);
    if (value != null) return ReceiptAmountModel(amount: value.toString(), formatted: value.toString());
    return null;
  }

  String get displayNumber =>
      receiptNumber?.isNotEmpty == true ? receiptNumber! : 'Receipt';

  String get displayGateway =>
      paymentMethodLabel?.isNotEmpty == true
          ? paymentMethodLabel!
          : (paymentMethod?.isNotEmpty == true ? paymentMethod! : 'Payment');

  String get displayDate => paidAt?.isNotEmpty == true ? paidAt! : '—';

  String get displayAmount =>
      paidAmount?.formatted?.isNotEmpty == true
          ? paidAmount!.formatted!
          : (paidAmount?.amount?.isNotEmpty == true ? paidAmount!.amount! : '—');

  String get displayRemainingDue =>
      remainingDue?.formatted?.isNotEmpty == true
          ? remainingDue!.formatted!
          : (remainingDue?.amount?.isNotEmpty == true ? remainingDue!.amount! : '৳0.00');

  String get displayStatus =>
      statusLabel?.trim().isNotEmpty == true
          ? statusLabel!.trim()
          : (status?.trim().isNotEmpty == true ? status!.trim() : 'Paid');

  String get displayTone => statusTone?.trim().isNotEmpty == true ? statusTone!.trim() : 'success';
}

class ReceiptAmountModel {
  final String? amount;
  final String? currency;
  final String? formatted;

  const ReceiptAmountModel({
    this.amount,
    this.currency,
    this.formatted,
  });

  factory ReceiptAmountModel.fromJson(Map<String, dynamic> json) {
    return ReceiptAmountModel(
      amount: json['amount']?.toString(),
      currency: json['currency']?.toString(),
      formatted: json['formatted']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'currency': currency,
        'formatted': formatted,
      };
}

Map<String, dynamic> _jsonMap(dynamic input) {
  final decoded = input is String ? json.decode(input) : input;
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is Map) {
    return decoded.map((key, value) => MapEntry(key.toString(), value));
  }
  return <String, dynamic>{};
}
