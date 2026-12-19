import '../../dashboard/model/supplier_dashboard_model.dart';
import '../../core/model/supplier_status_change_model.dart';

/// `GET /supplier/withdrawals/{withdrawal}`: one withdrawal, where it is
/// paid and its status history.
class SupplierWithdrawalDetailModel {
  final String id;
  final String reference;
  final SupplierMoney? amount;

  /// requested, under_review, approved, rejected, processing, paid, failed
  /// or reversed.
  final String status;
  final String statusLabel;

  /// info, warning, success or neutral.
  final String statusTone;
  final SupplierWithdrawalPayout payout;
  final String requestedAt;
  final String decidedAt;
  final String paidAt;

  /// Why it failed or was reversed, when it did.
  final String failureReason;

  /// The payment reference once it has been paid.
  final String externalReference;
  final List<SupplierStatusChange> history;

  const SupplierWithdrawalDetailModel({
    this.id = '',
    this.reference = '',
    this.amount,
    this.status = '',
    this.statusLabel = '',
    this.statusTone = '',
    this.payout = const SupplierWithdrawalPayout(),
    this.requestedAt = '',
    this.decidedAt = '',
    this.paidAt = '',
    this.failureReason = '',
    this.externalReference = '',
    this.history = const [],
  });

  factory SupplierWithdrawalDetailModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    return SupplierWithdrawalDetailModel(
      id: _text(data['id']),
      reference: _text(data['reference']),
      amount: SupplierMoney.fromJson(data['amount']),
      status: _text(data['status']),
      statusLabel: _text(data['status_label']),
      statusTone: _text(data['status_tone']),
      payout: data['payout'] is Map
          ? SupplierWithdrawalPayout.fromJson(Map<String, dynamic>.from(data['payout'] as Map))
          : const SupplierWithdrawalPayout(),
      requestedAt: _text(data['requested_at']),
      decidedAt: _text(data['decided_at']),
      paidAt: _text(data['paid_at']),
      failureReason: _text(data['failure_reason']),
      externalReference: _text(data['external_reference']),
      history: SupplierStatusChange.listFrom(data['history']),
    );
  }
}

/// Where a withdrawal is paid: the payout method's details at the time.
class SupplierWithdrawalPayout {
  final String type;
  final String typeLabel;
  final String label;
  final String maskedNumber;
  final String bankName;
  final String branchName;
  final String district;
  final String routingNumber;

  const SupplierWithdrawalPayout({
    this.type = '',
    this.typeLabel = '',
    this.label = '',
    this.maskedNumber = '',
    this.bankName = '',
    this.branchName = '',
    this.district = '',
    this.routingNumber = '',
  });

  factory SupplierWithdrawalPayout.fromJson(Map<String, dynamic> json) => SupplierWithdrawalPayout(
        type: _text(json['type']),
        typeLabel: _text(json['type_label']),
        label: _text(json['label']),
        maskedNumber: _text(json['masked_number']),
        bankName: _text(json['bank_name']),
        branchName: _text(json['branch_name']),
        district: _text(json['district']),
        routingNumber: _text(json['routing_number']),
      );
}

String _text(Object? value) => value == null ? '' : value.toString().trim();
