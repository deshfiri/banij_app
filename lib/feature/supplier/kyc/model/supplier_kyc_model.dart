/// `GET /supplier/kyc`: the supplier's KYC round (opened by the server if
/// there was none), what has been given, what is asked, and earlier rounds
/// with their decisions. Every KYC write answers with the same object.
library;

String? _text(Object? value) {
  final s = value?.toString().trim();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

bool _bool(Object? value) => value == true || value == 1 || value == '1' || value == 'true';

int? _int(Object? value) => value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

DateTime? _date(Object? value) => DateTime.tryParse(value?.toString() ?? '');

Map<String, dynamic> _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : const {};

List<Map<String, dynamic>> _items(Object? value) =>
    value is List ? value.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList() : const [];

class SupplierKycData {
  /// The grouped form for a round on a batch version (groups, options and
  /// slots); null for a round on the earlier flat list, which
  /// [requirements] carries instead.
  final Map<String, dynamic>? batch;

  /// Where the supplier is in the approval funnel (`kyc_pending`,
  /// `under_review`, `correction_required`, `approved`, …).
  final String supplierStatus;
  final SupplierKycRound round;

  /// Rounds the supplier has had, with their decisions.
  final List<SupplierKycHistoryEntry> history;

  /// What is asked, on the earlier flat list; empty for a batch round.
  final List<SupplierKycRequirement> requirements;

  const SupplierKycData({
    this.batch,
    this.supplierStatus = '',
    this.round = const SupplierKycRound(),
    this.history = const [],
    this.requirements = const [],
  });

  factory SupplierKycData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    final round = SupplierKycRound.fromJson(_map(data['round']));
    final given = {for (final d in round.documents) d.type};
    return SupplierKycData(
      batch: data['batch'] is Map ? _map(data['batch']) : null,
      supplierStatus: (_text(data['supplier_status']) ?? '').toLowerCase(),
      round: round,
      history: _items(data['history']).map(SupplierKycHistoryEntry.fromJson).toList(),
      requirements: [
        for (final m in _items(data['requirements'])) SupplierKycRequirement.fromJson(m, givenTypes: given),
      ],
    );
  }

  bool get isBatch => batch != null;

  /// Earlier rounds, without the current one.
  List<SupplierKycHistoryEntry> get previousRounds =>
      history.where((entry) => round.id.isEmpty || entry.id != round.id).toList();
}

/// The current round.
class SupplierKycRound {
  final String id;

  /// `draft`, `submitted`, `under_review`, `correction_required`,
  /// `approved`, `rejected`, …
  final String status;
  final String statusLabel;

  /// False while the round is with a reviewer, and once it is decided.
  final bool isEditable;

  /// The reviewer's message to the supplier; null when there is none.
  final String? decisionNote;

  /// Null until the round is sent for review.
  final DateTime? submittedAt;

  /// What has been given so far.
  final List<SupplierKycDocument> documents;

  const SupplierKycRound({
    this.id = '',
    this.status = '',
    this.statusLabel = '',
    this.isEditable = false,
    this.decisionNote,
    this.submittedAt,
    this.documents = const [],
  });

  factory SupplierKycRound.fromJson(Map<String, dynamic> m) => SupplierKycRound(
        id: _text(m['id']) ?? '',
        status: (_text(m['status']) ?? '').toLowerCase(),
        statusLabel: _text(m['status_label']) ?? '',
        isEditable: _bool(m['is_editable']),
        decisionNote: _text(m['decision_note']),
        submittedAt: _date(m['submitted_at']),
        documents: _items(m['documents']).map(SupplierKycDocument.fromJson).toList(),
      );
}

/// One file the supplier gave.
class SupplierKycDocument {
  /// Opens through `GET /supplier/kyc/documents/{document}`.
  final String id;

  /// The requirement it answers (its `key`).
  final String type;

  /// What it is ("National ID (front)").
  final String label;
  final String originalName;
  final int? sizeBytes;
  final String mimeType;

  const SupplierKycDocument({
    required this.id,
    this.type = '',
    this.label = '',
    this.originalName = '',
    this.sizeBytes,
    this.mimeType = '',
  });

  factory SupplierKycDocument.fromJson(Map<String, dynamic> m) => SupplierKycDocument(
        id: _text(m['id']) ?? '',
        type: _text(m['type']) ?? '',
        label: _text(m['label']) ?? '',
        originalName: _text(m['original_name']) ?? '',
        sizeBytes: _int(m['size_bytes']),
        mimeType: (_text(m['mime_type']) ?? '').toLowerCase(),
      );

  /// "820 B", "115 KB", "1.2 MB"; empty when unknown.
  String get sizeLabel {
    final bytes = sizeBytes;
    if (bytes == null) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// "E-Life Zone Horizontal Logo.png · 115 KB" (either part alone when
  /// the other is unknown).
  String get details => [originalName, sizeLabel].where((part) => part.isNotEmpty).join(' · ');
}

/// One round in `history`.
class SupplierKycHistoryEntry {
  final String id;
  final String status;
  final String statusLabel;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;

  /// The reviewer's message for that round; null when there was none.
  final String? decisionNote;

  const SupplierKycHistoryEntry({
    required this.id,
    this.status = '',
    this.statusLabel = '',
    this.submittedAt,
    this.reviewedAt,
    this.decisionNote,
  });

  factory SupplierKycHistoryEntry.fromJson(Map<String, dynamic> m) => SupplierKycHistoryEntry(
        id: _text(m['id']) ?? '',
        status: (_text(m['status']) ?? '').toLowerCase(),
        statusLabel: _text(m['status_label']) ?? '',
        submittedAt: _date(m['submitted_at']),
        reviewedAt: _date(m['reviewed_at']),
        decisionNote: _text(m['decision_note']),
      );
}

/// One item of the earlier flat list. The API leaves its shape open, so it
/// is read leniently: `key` (sent as `document_type`), `name`,
/// `instructions`, `is_required`, and what is held (`uploaded`,
/// `value_preview`).
class SupplierKycRequirement {
  final String key;
  final String name;
  final String? instructions;
  final bool isRequired;

  /// Something has been given: a file, a typed value, or a document of
  /// this type in the round.
  final bool isProvided;

  const SupplierKycRequirement({
    required this.key,
    this.name = '',
    this.instructions,
    this.isRequired = true,
    this.isProvided = false,
  });

  factory SupplierKycRequirement.fromJson(Map<String, dynamic> m, {Set<String> givenTypes = const {}}) {
    final key = _text(m['key']) ?? _text(m['document_type']) ?? '';
    final uploaded = m['uploaded'];
    final hasUpload = switch (uploaded) {
      null || false => false,
      List() => uploaded.isNotEmpty,
      Map() => uploaded.isNotEmpty,
      String() => uploaded.trim().isNotEmpty,
      _ => true,
    };
    return SupplierKycRequirement(
      key: key,
      name: _text(m['name']) ?? _text(m['label']) ?? key,
      instructions: _text(m['instructions']),
      isRequired: m.containsKey('is_required') ? _bool(m['is_required']) : true,
      isProvided: hasUpload || _text(m['value_preview']) != null || (key.isNotEmpty && givenTypes.contains(key)),
    );
  }
}
