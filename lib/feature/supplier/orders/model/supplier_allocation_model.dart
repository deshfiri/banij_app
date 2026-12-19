import '../../dashboard/model/supplier_dashboard_model.dart';
import '../../finance/model/supplier_payable_model.dart';

/// One page of `GET /supplier/allocations`: the order lines allocated to the
/// supplier, newest first, 20 to a page.
class SupplierAllocationPageModel {
  final List<SupplierAllocationModel> items;
  final int currentPage;
  final int lastPage;

  /// Every allocated line across all pages (`meta.total`); null when the
  /// response does not say.
  final int? total;
  final String nextLink;

  const SupplierAllocationPageModel({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total,
    this.nextLink = '',
  });

  bool get hasMore => nextLink.isNotEmpty || currentPage < lastPage;

  factory SupplierAllocationPageModel.fromJson(Map<String, dynamic> json) {
    final rows = json['data'] is List ? json['data'] as List : const [];
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    final links = json['links'] is Map ? json['links'] as Map : const {};
    final currentPage = _int(meta['current_page']) ?? 1;
    return SupplierAllocationPageModel(
      items: rows
          .whereType<Map>()
          .map((row) => SupplierAllocationModel.fromJson(Map<String, dynamic>.from(row)))
          .toList(growable: false),
      currentPage: currentPage,
      lastPage: _int(meta['last_page']) ?? currentPage,
      total: _int(meta['total']),
      nextLink: _text(links['next']),
    );
  }
}

/// An order line allocated to the supplier, with the supplier's own rate
/// and its payable (never the platform rate or margin).
class SupplierAllocationModel {
  final String id;
  final String orderReference;

  /// Raw order status (`shipped`, `ready_for_fulfillment`, …).
  final String orderStatus;
  final String placedAt;
  final String productName;

  /// Public id of the variation, when there is one (an id, not a label).
  final String variant;
  final int? quantity;
  final SupplierMoney? supplierRate;
  final String allocatedAt;

  /// Null until the line has a payable.
  final SupplierAllocationPayable? payable;

  const SupplierAllocationModel({
    this.id = '',
    this.orderReference = '',
    this.orderStatus = '',
    this.placedAt = '',
    this.productName = '',
    this.variant = '',
    this.quantity,
    this.supplierRate,
    this.allocatedAt = '',
    this.payable,
  });

  /// One line, or a detail response (`{"data": {...}}`).
  factory SupplierAllocationModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map && !json.containsKey('order_reference')) {
      return SupplierAllocationModel.fromJson(Map<String, dynamic>.from(json['data'] as Map));
    }
    return SupplierAllocationModel._fromLine(json);
  }

  factory SupplierAllocationModel._fromLine(Map<String, dynamic> json) => SupplierAllocationModel(
        id: _text(json['id']),
        orderReference: _text(json['order_reference']),
        orderStatus: _text(json['order_status']),
        placedAt: _text(json['placed_at']),
        productName: _text(json['product_name']),
        variant: _text(json['variant']),
        quantity: _int(json['quantity']),
        supplierRate: SupplierMoney.fromJson(json['supplier_rate']),
        allocatedAt: _text(json['allocated_at']),
        payable: json['payable'] is Map
            ? SupplierAllocationPayable.fromJson(Map<String, dynamic>.from(json['payable'] as Map))
            : null,
      );

  /// When the order was placed, else when the line was allocated.
  DateTime? get date => DateTime.tryParse(placedAt) ?? DateTime.tryParse(allocatedAt);
}

/// What the supplier is owed for an allocated line.
class SupplierAllocationPayable {
  final String id;
  final String reference;

  /// pending, eligible, settled, partially_reversed, reversed, cancelled
  /// or on_hold.
  final String status;
  final String statusLabel;

  /// info, success, warning or neutral.
  final String statusTone;
  final SupplierMoney? grossAmount;
  final SupplierMoney? netAmount;
  final String deliveredAt;
  final String paymentSettledAt;
  final String eligibleAt;

  /// Reversals on the payable (the detail response only).
  final List<SupplierPayableReversalModel> reversals;

  const SupplierAllocationPayable({
    this.id = '',
    this.reference = '',
    this.status = '',
    this.statusLabel = '',
    this.statusTone = '',
    this.grossAmount,
    this.netAmount,
    this.deliveredAt = '',
    this.paymentSettledAt = '',
    this.eligibleAt = '',
    this.reversals = const [],
  });

  factory SupplierAllocationPayable.fromJson(Map<String, dynamic> json) => SupplierAllocationPayable(
        id: _text(json['id']),
        reference: _text(json['reference']),
        status: _text(json['status']),
        statusLabel: _text(json['status_label']),
        statusTone: _text(json['status_tone']),
        grossAmount: SupplierMoney.fromJson(json['gross_amount']),
        netAmount: SupplierMoney.fromJson(json['net_amount']),
        deliveredAt: _text(json['delivered_at']),
        paymentSettledAt: _text(json['payment_settled_at']),
        eligibleAt: _text(json['eligible_at']),
        reversals: json['reversals'] is List
            ? (json['reversals'] as List)
                .whereType<Map>()
                .map((row) => SupplierPayableReversalModel.fromJson(Map<String, dynamic>.from(row)))
                .toList(growable: false)
            : const [],
      );
}

String _text(Object? value) => value == null ? '' : value.toString().trim();

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}
