import '../../dashboard/model/supplier_dashboard_model.dart';

class SupplierPayablesPageModel {
  final List<SupplierPayableModel> items;
  final List<SupplierPayableStatusModel> statuses;
  final Map<String, dynamic> links;
  final Map<String, dynamic> meta;
  final int? currentPage;
  final int? lastPage;

  const SupplierPayablesPageModel({
    this.items = const [],
    this.statuses = const [],
    this.links = const {},
    this.meta = const {},
    this.currentPage,
    this.lastPage,
  });

  factory SupplierPayablesPageModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['data'] is List ? json['data'] as List : const [];
    final rawStatuses = json['statuses'] is List
        ? json['statuses'] as List
        : const [];
    final links = json['links'] is Map
        ? Map<String, dynamic>.from(json['links'] as Map)
        : const <String, dynamic>{};
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};

    return SupplierPayablesPageModel(
      items: rawItems
          .whereType<Map>()
          .map(
            (item) =>
                SupplierPayableModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
      statuses: rawStatuses
          .whereType<Map>()
          .map(
            (item) => SupplierPayableStatusModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
      links: links,
      meta: meta,
      currentPage: _toInt(meta['current_page']),
      lastPage: _toInt(meta['last_page']),
    );
  }

  bool get hasMore {
    final nextLink = links['next']?.toString() ?? '';
    if (nextLink.isNotEmpty) return true;
    return currentPage != null && lastPage != null && currentPage! < lastPage!;
  }
}

class SupplierPayableModel {
  final String id;
  final String reference;
  final String orderReference;
  final String productName;
  final String variantLabel;
  final int quantity;
  final SupplierMoney? supplierRate;
  final SupplierMoney? grossAmount;
  final SupplierMoney? netAmount;
  final String status;
  final String statusLabel;
  final String statusTone;
  final String deliveredAt;
  final String paymentSettledAt;
  final String eligibleAt;
  final String settledAt;
  final String settlementReference;
  final String createdAt;
  final List<SupplierPayableReversalModel> reversals;
  final List<SupplierPayableHistoryModel> history;

  const SupplierPayableModel({
    this.id = '',
    this.reference = '',
    this.orderReference = '',
    this.productName = '',
    this.variantLabel = '',
    this.quantity = 0,
    this.supplierRate,
    this.grossAmount,
    this.netAmount,
    this.status = '',
    this.statusLabel = '',
    this.statusTone = '',
    this.deliveredAt = '',
    this.paymentSettledAt = '',
    this.eligibleAt = '',
    this.settledAt = '',
    this.settlementReference = '',
    this.createdAt = '',
    this.reversals = const [],
    this.history = const [],
  });

  factory SupplierPayableModel.fromJson(Map<String, dynamic> json) {
    final reversals = json['reversals'] is List
        ? json['reversals'] as List
        : const [];
    final history = json['history'] is List
        ? json['history'] as List
        : const [];
    final status = (json['status'] ?? '').toString();

    return SupplierPayableModel(
      id: (json['id'] ?? '').toString(),
      reference: (json['reference'] ?? '').toString(),
      orderReference: (json['order_reference'] ?? '').toString(),
      productName: (json['product_name'] ?? '').toString(),
      variantLabel: (json['variant_label'] ?? '').toString(),
      quantity: _toInt(json['quantity']) ?? 0,
      supplierRate: SupplierMoney.fromJson(json['supplier_rate']),
      grossAmount: SupplierMoney.fromJson(json['gross_amount']),
      netAmount: SupplierMoney.fromJson(json['net_amount']),
      status: status,
      statusLabel: (json['status_label'] ?? status).toString(),
      statusTone: (json['status_tone'] ?? '').toString(),
      deliveredAt: (json['delivered_at'] ?? '').toString(),
      paymentSettledAt: (json['payment_settled_at'] ?? '').toString(),
      eligibleAt: (json['eligible_at'] ?? '').toString(),
      settledAt: (json['settled_at'] ?? '').toString(),
      settlementReference: (json['settlement_reference'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      reversals: reversals
          .whereType<Map>()
          .map(
            (item) => SupplierPayableReversalModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
      history: history
          .whereType<Map>()
          .map(
            (item) => SupplierPayableHistoryModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
    );
  }
}

class SupplierPayableStatusModel {
  final String value;
  final String label;

  const SupplierPayableStatusModel({this.value = '', this.label = ''});

  factory SupplierPayableStatusModel.fromJson(Map<String, dynamic> json) =>
      SupplierPayableStatusModel(
        value: (json['value'] ?? '').toString(),
        label: (json['label'] ?? json['value'] ?? '').toString(),
      );
}

class SupplierPayableReversalModel {
  final int quantity;
  final SupplierMoney? amount;
  final String reason;
  final String walletReference;
  final String createdAt;

  const SupplierPayableReversalModel({
    this.quantity = 0,
    this.amount,
    this.reason = '',
    this.walletReference = '',
    this.createdAt = '',
  });

  factory SupplierPayableReversalModel.fromJson(Map<String, dynamic> json) =>
      SupplierPayableReversalModel(
        quantity: _toInt(json['quantity']) ?? 0,
        amount: SupplierMoney.fromJson(json['amount']),
        reason: (json['reason'] ?? '').toString(),
        walletReference: (json['wallet_reference'] ?? '').toString(),
        createdAt: (json['created_at'] ?? '').toString(),
      );
}

class SupplierPayableHistoryModel {
  final String previousStatus;
  final String newStatus;
  final String reason;
  final String changedAt;

  const SupplierPayableHistoryModel({
    this.previousStatus = '',
    this.newStatus = '',
    this.reason = '',
    this.changedAt = '',
  });

  factory SupplierPayableHistoryModel.fromJson(Map<String, dynamic> json) =>
      SupplierPayableHistoryModel(
        previousStatus: (json['previous_status'] ?? '').toString(),
        newStatus: (json['new_status'] ?? '').toString(),
        reason: (json['reason'] ?? '').toString(),
        changedAt: (json['changed_at'] ?? '').toString(),
      );
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}
