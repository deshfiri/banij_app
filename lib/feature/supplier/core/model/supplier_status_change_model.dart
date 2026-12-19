/// One step in a record's status history (withdrawal, fulfilment
/// commitment): from what, to what, why, when and, when the API says, by
/// whom.
class SupplierStatusChange {
  final String previousStatus;
  final String newStatus;
  final String reason;
  final String changedAt;

  /// Supplier, Staff, System or Scheduled check; empty when not given.
  final String changedBy;

  const SupplierStatusChange({
    this.previousStatus = '',
    this.newStatus = '',
    this.reason = '',
    this.changedAt = '',
    this.changedBy = '',
  });

  factory SupplierStatusChange.fromJson(Map<String, dynamic> json) => SupplierStatusChange(
        previousStatus: _text(json['previous_status']),
        newStatus: _text(json['new_status']),
        reason: _text(json['reason']),
        changedAt: _text(json['changed_at']),
        changedBy: _text(json['changed_by']),
      );

  /// The `history` list of a detail response; empty when absent.
  static List<SupplierStatusChange> listFrom(Object? raw) => raw is List
      ? raw.whereType<Map>().map((row) => SupplierStatusChange.fromJson(Map<String, dynamic>.from(row))).toList(growable: false)
      : const [];
}

String _text(Object? value) => value == null ? '' : value.toString().trim();
