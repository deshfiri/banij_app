import 'package:intl/intl.dart';

import '../../auth/model/response_model.dart';

/// Everything the supplier dashboard shows, loaded in one go by
/// `SupplierDashboardRx.fetchDashboard`.
class SupplierDashboardData {
  /// `GET /supplier/auth/me`.
  final SupplierAccountModel profile;

  /// `GET /supplier/wallet`; null when that request failed.
  final SupplierWalletModel? wallet;
  final SupplierActivityCounts counts;

  const SupplierDashboardData({
    required this.profile,
    required this.wallet,
    this.counts = const SupplierActivityCounts(),
  });

  bool get walletFailed => wallet == null;
}

/// Money as the API sends it:
/// `{"amount": "1250.00", "currency": "BDT", "formatted": "৳1,250.00"}`.
class SupplierMoney {
  final double amount;
  final String currency;
  final String formatted;

  const SupplierMoney({this.amount = 0, this.currency = 'BDT', this.formatted = ''});

  static const zero = SupplierMoney(formatted: '৳0.00');

  /// Null when [json] is not a money object.
  static SupplierMoney? fromJson(dynamic json) {
    if (json is! Map) return null;
    final raw = json['amount'];
    return SupplierMoney(
      amount: raw is num ? raw.toDouble() : double.tryParse(raw?.toString() ?? '') ?? 0,
      currency: json['currency']?.toString() ?? 'BDT',
      formatted: json['formatted']?.toString() ?? '',
    );
  }

  /// The server's formatted text, or the amount when it sent none.
  String get display => formatted.isNotEmpty ? formatted : '৳${amount.toStringAsFixed(2)}';
}

/// `GET /supplier/wallet`: balances, payable totals and the latest
/// statement entries.
class SupplierWalletModel {
  /// Null until the first movement opens the wallet.
  final SupplierWalletBalances? balances;
  final SupplierPayableTotals payables;
  final List<SupplierLedgerEntry> recentEntries;

  const SupplierWalletModel({
    this.balances,
    this.payables = const SupplierPayableTotals(),
    this.recentEntries = const [],
  });

  factory SupplierWalletModel.fromJson(Map<String, dynamic> json) {
    // Tolerate a `data` envelope, although the API documents none.
    final body = !json.containsKey('payable_totals') && json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final entries = body['recent_entries'];
    return SupplierWalletModel(
      balances: body['wallet'] is Map ? SupplierWalletBalances.fromJson(body['wallet'] as Map) : null,
      payables: body['payable_totals'] is Map
          ? SupplierPayableTotals.fromJson(body['payable_totals'] as Map)
          : const SupplierPayableTotals(),
      recentEntries: entries is List
          ? entries.whereType<Map>().map(SupplierLedgerEntry.fromJson).toList(growable: false)
          : const [],
    );
  }
}

class SupplierWalletBalances {
  final SupplierMoney? total;
  final SupplierMoney? available;
  final SupplierMoney? availableForWithdrawal;
  final SupplierMoney? reserved;
  final SupplierMoney? platformCredit;

  const SupplierWalletBalances({
    this.total,
    this.available,
    this.availableForWithdrawal,
    this.reserved,
    this.platformCredit,
  });

  factory SupplierWalletBalances.fromJson(Map json) => SupplierWalletBalances(
        total: SupplierMoney.fromJson(json['total']),
        available: SupplierMoney.fromJson(json['available']),
        availableForWithdrawal: SupplierMoney.fromJson(json['available_for_withdrawal']),
        reserved: SupplierMoney.fromJson(json['reserved']),
        platformCredit: SupplierMoney.fromJson(json['platform_credit']),
      );
}

/// Payables by stage: pending → eligible → settled (credited to the wallet).
class SupplierPayableTotals {
  final SupplierMoney? pending;
  final SupplierMoney? eligible;
  final SupplierMoney? settled;

  const SupplierPayableTotals({this.pending, this.eligible, this.settled});

  factory SupplierPayableTotals.fromJson(Map json) => SupplierPayableTotals(
        pending: SupplierMoney.fromJson(json['pending']),
        eligible: SupplierMoney.fromJson(json['eligible']),
        settled: SupplierMoney.fromJson(json['settled']),
      );

  double get sum => (pending?.amount ?? 0) + (eligible?.amount ?? 0) + (settled?.amount ?? 0);

  /// [sum] in the stages' currency ("৳6,200.00").
  String get formattedSum {
    final currency = (pending ?? eligible ?? settled)?.currency ?? 'BDT';
    const symbols = {'BDT': '৳', 'USD': '\$', 'EUR': '€', 'GBP': '£'};
    return '${symbols[currency] ?? '$currency '}${NumberFormat('#,##0.00', 'en_US').format(sum)}';
  }
}

/// One wallet statement line ("Payable settlement +৳500.00").
class SupplierLedgerEntry {
  final String id;
  final String reference;
  final String typeLabel;
  final String description;
  final bool isCredit;
  final SupplierMoney? amount;
  final DateTime? createdAt;

  const SupplierLedgerEntry({
    this.id = '',
    this.reference = '',
    this.typeLabel = '',
    this.description = '',
    this.isCredit = false,
    this.amount,
    this.createdAt,
  });

  factory SupplierLedgerEntry.fromJson(Map json) => SupplierLedgerEntry(
        id: json['id']?.toString() ?? '',
        reference: json['reference']?.toString() ?? '',
        typeLabel: json['type_label']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        isCredit: json['is_credit'] == true,
        amount: SupplierMoney.fromJson(json['amount']),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );

  /// Shown as the row title: the type, else the description.
  String get title => typeLabel.isNotEmpty ? typeLabel : description;
}

/// The supplier's listing, offer and stock figures for the metric cards.
/// A null figure could not be loaded (shown as "—").
class SupplierActivityCounts {
  /// Listings approved or partially approved.
  final int? activeListings;

  /// Listings submitted or under review.
  final int? listingsInReview;

  /// Offers the supplier holds (offers exist only once approved).
  final int? offers;
  final SupplierStockSummary? stock;

  const SupplierActivityCounts({this.activeListings, this.listingsInReview, this.offers, this.stock});

  /// A supplier who is not operational cannot have any of these yet.
  static const none = SupplierActivityCounts(
    activeListings: 0,
    listingsInReview: 0,
    offers: 0,
    stock: SupplierStockSummary(),
  );
}

/// `GET /supplier/stock`: every offer with its approved quantity.
class SupplierStockSummary {
  /// Units across all offers (the quantities staff last approved).
  final int units;
  final int offers;

  /// Offers whose availability update awaits staff review.
  final int pendingUpdates;

  const SupplierStockSummary({this.units = 0, this.offers = 0, this.pendingUpdates = 0});

  factory SupplierStockSummary.fromJson(Map<String, dynamic> json) {
    final rows = (json['data'] is List ? json['data'] as List : const []).whereType<Map>();
    var units = 0;
    var pending = 0;
    for (final row in rows) {
      final quantity = row['available_quantity'];
      units += quantity is num ? quantity.toInt() : int.tryParse(quantity?.toString() ?? '') ?? 0;
      if (row['pending_update'] == true) pending++;
    }
    return SupplierStockSummary(units: units, offers: rows.length, pendingUpdates: pending);
  }
}

/// What the approval card offers as its button.
enum SupplierApprovalAction { openApplication, viewHistory, none }

/// Where a supplier stands in the approval funnel, for the dashboard's
/// approval card: which of the four steps (Registered, Documents, Review,
/// Approved) is in progress, the tone, copy and next action.
class SupplierApprovalState {
  static const List<String> stepKeys = [
    'supplier_step_registered',
    'supplier_step_documents',
    'supplier_step_review',
    'supplier_step_approved',
  ];

  /// Index of the step in progress; [stepKeys.length] when all are done.
  final int activeStep;

  /// success, info, warning or danger (see `HeroStatusPill.toneColor`).
  final String tone;
  final String titleKey;
  final String messageKey;
  final SupplierApprovalAction action;
  final String? actionLabelKey;

  const SupplierApprovalState._({
    required this.activeStep,
    required this.tone,
    required this.titleKey,
    required this.messageKey,
    this.action = SupplierApprovalAction.none,
    this.actionLabelKey,
  });

  bool get isComplete => activeStep >= stepKeys.length;

  /// From the API `status` (draft, verification_pending, kyc_pending,
  /// under_review, correction_required, approved, rejected, suspended,
  /// closed). Unknown values read as an application still in progress.
  factory SupplierApprovalState.of(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'verification_pending':
        return const SupplierApprovalState._(
          activeStep: 1,
          tone: 'info',
          titleKey: 'supplier_status_verification_title',
          messageKey: 'supplier_status_verification_msg',
        );
      case 'kyc_pending':
        return const SupplierApprovalState._(
          activeStep: 1,
          tone: 'warning',
          titleKey: 'supplier_status_kyc_title',
          messageKey: 'upload_kyc_desc',
          action: SupplierApprovalAction.openApplication,
          actionLabelKey: 'open_application',
        );
      case 'correction_required':
        return const SupplierApprovalState._(
          activeStep: 1,
          tone: 'warning',
          titleKey: 'supplier_status_correction_title',
          messageKey: 'supplier_status_correction_msg',
          action: SupplierApprovalAction.openApplication,
          actionLabelKey: 'supplier_update_documents',
        );
      case 'under_review':
        return const SupplierApprovalState._(
          activeStep: 2,
          tone: 'info',
          titleKey: 'supplier_status_review_title',
          messageKey: 'supplier_status_review_msg',
          action: SupplierApprovalAction.viewHistory,
          actionLabelKey: 'verification_history',
        );
      case 'approved':
        return const SupplierApprovalState._(
          activeStep: 4,
          tone: 'success',
          titleKey: 'supplier_status_approved_title',
          messageKey: 'supplier_status_approved_msg',
        );
      case 'rejected':
        return const SupplierApprovalState._(
          activeStep: 2,
          tone: 'danger',
          titleKey: 'supplier_status_rejected_title',
          messageKey: 'supplier_status_rejected_msg',
          action: SupplierApprovalAction.viewHistory,
          actionLabelKey: 'verification_history',
        );
      case 'suspended':
        return const SupplierApprovalState._(
          activeStep: 4,
          tone: 'danger',
          titleKey: 'supplier_status_suspended_title',
          messageKey: 'supplier_status_suspended_msg',
        );
      case 'closed':
        return const SupplierApprovalState._(
          activeStep: 4,
          tone: 'danger',
          titleKey: 'supplier_status_closed_title',
          messageKey: 'supplier_status_closed_msg',
        );
      default: // draft and anything new
        return const SupplierApprovalState._(
          activeStep: 1,
          tone: 'warning',
          titleKey: 'supplier_status_draft_title',
          messageKey: 'supplier_status_draft_msg',
          action: SupplierApprovalAction.openApplication,
          actionLabelKey: 'open_application',
        );
    }
  }
}
