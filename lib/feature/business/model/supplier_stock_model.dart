class SupplierStockOfferModel {
  final String id;
  final String productName;
  final String? variant;
  final int availableQuantity;
  final bool hasPendingUpdate;
  final List<SupplierStockUpdateModel> recentUpdates;

  const SupplierStockOfferModel({
    required this.id,
    required this.productName,
    this.variant,
    this.availableQuantity = 0,
    this.hasPendingUpdate = false,
    this.recentUpdates = const [],
  });

  factory SupplierStockOfferModel.fromJson(Map<String, dynamic> json) {
    final updates = json['recent_updates'];
    return SupplierStockOfferModel(
      id: (json['id'] ?? '').toString(),
      productName: (json['product_name'] ?? '').toString(),
      variant: json['variant']?.toString(),
      availableQuantity: _stockInt(json['available_quantity']) ?? 0,
      hasPendingUpdate: json['pending_update'] == true,
      recentUpdates: updates is List
          ? updates
                .map(SupplierStockUpdateModel.fromJson)
                .toList(growable: false)
          : const [],
    );
  }
}

class SupplierStockUpdateModel {
  final int? quantity;
  final String status;
  final String statusLabel;
  final String createdAt;

  const SupplierStockUpdateModel({
    this.quantity,
    this.status = '',
    this.statusLabel = '',
    this.createdAt = '',
  });

  factory SupplierStockUpdateModel.fromJson(dynamic value) {
    final Map<String, dynamic> row = value is Map
        ? Map<String, dynamic>.from(value)
        : const {};
    final values = value is List ? value : const [];
    final status =
        _firstText(row, const ['status', 'state']) ??
        _firstStatus(values) ??
        '';
    final label = _firstText(row, const ['status_label', 'label']) ?? status;
    final createdAt =
        _firstText(row, const ['created_at', 'submitted_at', 'updated_at']) ??
        _firstDate(values) ??
        '';

    return SupplierStockUpdateModel(
      quantity:
          _stockInt(row['quantity'] ?? row['new_quantity']) ??
          _firstInt(values),
      status: status,
      statusLabel: label,
      createdAt: createdAt,
    );
  }
}

int? _stockInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

String? _firstText(Map<String, dynamic> row, List<String> keys) {
  for (final key in keys) {
    final value = row[key]?.toString().trim();
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}

int? _firstInt(List values) {
  for (final value in values) {
    final parsed = _stockInt(value);
    if (parsed != null) return parsed;
  }
  return null;
}

String? _firstStatus(List values) {
  const statuses = {
    'pending',
    'approved',
    'rejected',
    'returned',
    'cancelled',
    'on_hold',
  };
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (statuses.contains(text.toLowerCase())) return text;
  }
  return null;
}

String? _firstDate(List values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (DateTime.tryParse(text) != null) return text;
  }
  return null;
}
