import '../../core/model/supplier_status_change_model.dart';

/// One page of `GET /supplier/fulfilment`: the supplier's commitments,
/// newest first, 20 to a page.
class SupplierFulfilmentPageModel {
  final List<SupplierFulfilmentModel> items;
  final int currentPage;
  final int lastPage;

  /// Every commitment across all pages (`meta.total`); null when unknown.
  final int? total;
  final String nextLink;

  const SupplierFulfilmentPageModel({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total,
    this.nextLink = '',
  });

  bool get hasMore => nextLink.isNotEmpty || currentPage < lastPage;

  factory SupplierFulfilmentPageModel.fromJson(Map<String, dynamic> json) {
    final rows = json['data'] is List ? json['data'] as List : const [];
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    final links = json['links'] is Map ? json['links'] as Map : const {};
    final currentPage = _int(meta['current_page']) ?? 1;
    return SupplierFulfilmentPageModel(
      items: rows
          .whereType<Map>()
          .map((row) => SupplierFulfilmentModel.fromJson(Map<String, dynamic>.from(row)))
          .toList(growable: false),
      currentPage: currentPage,
      lastPage: _int(meta['last_page']) ?? currentPage,
      total: _int(meta['total']),
      nextLink: _text(links['next']),
    );
  }
}

/// The moves `POST /supplier/fulfilment/{commitment}/advance` accepts.
abstract final class SupplierFulfilmentAction {
  static const confirm = 'confirm';

  /// Cancels the commitment; needs a reason.
  static const decline = 'decline';
  static const startPreparing = 'start_preparing';
  static const markReady = 'mark_ready';
}

/// A commitment to supply an order line: what, how much, by when, its
/// status and the moves the supplier may make now.
class SupplierFulfilmentModel {
  final String id;
  final String reference;

  /// awaiting_confirmation, confirmed, preparing, ready, failed or
  /// cancelled.
  final String status;
  final String statusLabel;

  /// warning, info, success, danger or neutral.
  final String statusTone;

  /// Failed or cancelled: nothing more will happen to it.
  final bool isTerminal;
  final String productName;
  final String sku;
  final int? quantity;

  /// ready_stock, on_demand or pre_order.
  final String supplyMode;
  final String supplyModeLabel;
  final int? leadTimeDays;
  final String dueAt;
  final String confirmationDueAt;

  /// When true, `confirm` needs an expected-ready date.
  final bool needsExpectedReadyAt;
  final String expectedReadyAt;
  final String failedReason;
  final String cancelledReason;

  /// The `action` values `advance` accepts right now.
  final List<String> availableActions;

  /// Status history, newest last (the detail response only).
  final List<SupplierStatusChange> history;

  const SupplierFulfilmentModel({
    this.id = '',
    this.reference = '',
    this.status = '',
    this.statusLabel = '',
    this.statusTone = '',
    this.isTerminal = false,
    this.productName = '',
    this.sku = '',
    this.quantity,
    this.supplyMode = '',
    this.supplyModeLabel = '',
    this.leadTimeDays,
    this.dueAt = '',
    this.confirmationDueAt = '',
    this.needsExpectedReadyAt = false,
    this.expectedReadyAt = '',
    this.failedReason = '',
    this.cancelledReason = '',
    this.availableActions = const [],
    this.history = const [],
  });

  /// One commitment, or a detail response (`{"data": {...}}`).
  factory SupplierFulfilmentModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map && !json.containsKey('reference')) {
      return SupplierFulfilmentModel.fromJson(Map<String, dynamic>.from(json['data'] as Map));
    }
    final actions = json['available_actions'];
    return SupplierFulfilmentModel(
      id: _text(json['id']),
      reference: _text(json['reference']),
      status: _text(json['status']),
      statusLabel: _text(json['status_label']),
      statusTone: _text(json['status_tone']),
      isTerminal: json['is_terminal'] == true,
      productName: _text(json['product_name']),
      sku: _text(json['sku']),
      quantity: _int(json['quantity']),
      supplyMode: _text(json['supply_mode']),
      supplyModeLabel: _text(json['supply_mode_label']),
      leadTimeDays: _int(json['lead_time_days']),
      dueAt: _text(json['due_at']),
      confirmationDueAt: _text(json['confirmation_due_at']),
      needsExpectedReadyAt: json['needs_expected_ready_at'] == true,
      expectedReadyAt: _text(json['expected_ready_at']),
      failedReason: _text(json['failed_reason']),
      cancelledReason: _text(json['cancelled_reason']),
      availableActions: actions is List
          ? actions.map(_text).where((action) => action.isNotEmpty).toList(growable: false)
          : const [],
      history: SupplierStatusChange.listFrom(json['history']),
    );
  }

  DateTime? get due => DateTime.tryParse(dueAt);
  DateTime? get confirmationDue => DateTime.tryParse(confirmationDueAt);
  DateTime? get expectedReady => DateTime.tryParse(expectedReadyAt);
  bool get isAwaitingConfirmation => status == 'awaiting_confirmation';
}

String _text(Object? value) => value == null ? '' : value.toString().trim();

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}
