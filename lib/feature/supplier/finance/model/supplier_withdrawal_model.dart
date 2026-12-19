import '../../../partner/dashboard/model/wholesale_cart_model.dart';

class SupplierWithdrawalModel {
  final String id;
  final String reference;
  final WholesalePrice? amount;
  final String status;
  final String statusLabel;
  final String statusTone;
  final String payoutLabel;
  final String payoutMaskedNumber;
  final String requestedAt;
  final String paidAt;

  const SupplierWithdrawalModel({
    this.id = '',
    this.reference = '',
    this.amount,
    this.status = '',
    this.statusLabel = '',
    this.statusTone = '',
    this.payoutLabel = '',
    this.payoutMaskedNumber = '',
    this.requestedAt = '',
    this.paidAt = '',
  });

  factory SupplierWithdrawalModel.fromJson(Map<String, dynamic> json) {
    final payout = json['payout'] is Map
        ? Map<String, dynamic>.from(json['payout'] as Map)
        : const <String, dynamic>{};
    final amount = json['amount'] is Map
        ? WholesalePrice.fromJson(
            Map<String, dynamic>.from(json['amount'] as Map),
          )
        : null;

    return SupplierWithdrawalModel(
      id: (json['id'] ?? '').toString(),
      reference: (json['reference'] ?? json['ref'] ?? '').toString(),
      amount: amount,
      status: (json['status'] ?? '').toString(),
      statusLabel: (json['status_label'] ?? json['status'] ?? 'Pending')
          .toString(),
      statusTone: (json['status_tone'] ?? '').toString(),
      payoutLabel:
          (payout['type_label'] ??
                  payout['label'] ??
                  payout['type'] ??
                  'Payout')
              .toString(),
      payoutMaskedNumber:
          (payout['masked_number'] ?? payout['account_number'] ?? '')
              .toString(),
      requestedAt: (json['requested_at'] ?? json['created_at'] ?? '')
          .toString(),
      paidAt: (json['paid_at'] ?? '').toString(),
    );
  }

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return reference.toLowerCase().contains(needle) ||
        statusLabel.toLowerCase().contains(needle) ||
        payoutLabel.toLowerCase().contains(needle);
  }
}

class SupplierWithdrawalOptionsModel {
  final WholesalePrice? availableBalance;
  final WholesalePrice? minimum;
  final WholesalePrice? maximum;
  final List<SupplierPayoutMethodModel> methods;

  const SupplierWithdrawalOptionsModel({
    this.availableBalance,
    this.minimum,
    this.maximum,
    this.methods = const [],
  });

  factory SupplierWithdrawalOptionsModel.fromJson(Map<String, dynamic> json) {
    final body = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final methodsJson = body['methods'] is List
        ? body['methods'] as List
        : const [];
    return SupplierWithdrawalOptionsModel(
      availableBalance: body['available_balance'] is Map
          ? WholesalePrice.fromJson(
              Map<String, dynamic>.from(body['available_balance'] as Map),
            )
          : null,
      minimum: body['minimum'] is Map
          ? WholesalePrice.fromJson(
              Map<String, dynamic>.from(body['minimum'] as Map),
            )
          : null,
      maximum: body['maximum'] is Map
          ? WholesalePrice.fromJson(
              Map<String, dynamic>.from(body['maximum'] as Map),
            )
          : null,
      methods: methodsJson
          .whereType<Map>()
          .map(
            (item) => SupplierPayoutMethodModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
    );
  }
}

class SupplierPayoutMethodModel {
  final String id;
  final String label;
  final String typeLabel;
  final String maskedNumber;
  final bool isDefault;

  const SupplierPayoutMethodModel({
    this.id = '',
    this.label = '',
    this.typeLabel = '',
    this.maskedNumber = '',
    this.isDefault = false,
  });

  factory SupplierPayoutMethodModel.fromJson(Map<String, dynamic> json) =>
      SupplierPayoutMethodModel(
        id: (json['id'] ?? '').toString(),
        label: (json['label'] ?? json['name'] ?? '').toString(),
        typeLabel: (json['type_label'] ?? json['type'] ?? 'Payout').toString(),
        maskedNumber: (json['masked_number'] ?? json['account_number'] ?? '')
            .toString(),
        isDefault: json['is_default'] == true,
      );
}
