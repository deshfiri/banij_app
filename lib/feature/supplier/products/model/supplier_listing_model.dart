class SupplierListingModel {
  final String id;
  final String reference;
  final String productName;
  final String status;
  final String statusLabel;
  final String updatedAt;
  final String description;
  final String categorySuggestion;
  final String brandSuggestion;
  final String supplierNote;
  final bool isEditable;
  final String decisionNote;
  final List<SupplierListingVariantModel> items;
  final String? primaryImageUrl;
  final List<SupplierListingHistoryModel> history;

  const SupplierListingModel({
    required this.id,
    required this.reference,
    required this.productName,
    required this.status,
    required this.statusLabel,
    required this.updatedAt,
    this.description = '',
    this.categorySuggestion = '',
    this.brandSuggestion = '',
    this.supplierNote = '',
    this.isEditable = false,
    this.decisionNote = '',
    this.items = const [],
    this.primaryImageUrl,
    this.history = const [],
  });

  factory SupplierListingModel.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final productName = product is Map
        ? (product['name'] ?? product['title'] ?? product['product_name'])
        : (json['product_name'] ?? json['name']);
    final status = (json['status'] ?? json['listing_status'] ?? '').toString();

    final rawItems = json['items'] is List ? json['items'] as List : const [];
    final items = rawItems
        .whereType<Map>()
        .map(
          (item) => SupplierListingVariantModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList(growable: false);

    final media = json['media'] is List ? json['media'] as List : const [];
    String? primaryImageUrl;
    for (final item in media.whereType<Map>()) {
      final map = Map<String, dynamic>.from(item);
      if ((map['role'] ?? '').toString().toLowerCase() == 'primary') {
        primaryImageUrl =
            (map['download_url'] ?? map['url'] ?? map['image_url'])?.toString();
        break;
      }
    }
    primaryImageUrl ??= media.isNotEmpty && media.first is Map
        ? ((media.first as Map)['download_url'] ?? (media.first as Map)['url'])
              ?.toString()
        : null;

    final historyJson = json['status_history'] is List
        ? json['status_history'] as List
        : const [];
    final history = historyJson
        .whereType<Map>()
        .map(
          (item) => SupplierListingHistoryModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList(growable: false);

    return SupplierListingModel(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      reference:
          (json['reference'] ??
                  json['reference_number'] ??
                  json['listing_reference'] ??
                  json['code'] ??
                  '')
              .toString(),
      productName: productName?.toString().trim().isNotEmpty == true
          ? productName.toString()
          : 'Unnamed product',
      status: status,
      statusLabel: (json['status_label'] ?? json['statusLabel'] ?? status)
          .toString(),
      updatedAt:
          (json['updated_at'] ?? json['updatedAt'] ?? json['created_at'] ?? '')
              .toString(),
      description: (json['description'] ?? '').toString(),
      categorySuggestion: (json['category_suggestion'] ?? '').toString(),
      brandSuggestion: (json['brand_suggestion'] ?? '').toString(),
      supplierNote: (json['supplier_note'] ?? '').toString(),
      isEditable:
          json['is_editable'] == true || status.toLowerCase().contains('draft'),
      decisionNote: (json['decision_note'] ?? '').toString(),
      items: items,
      primaryImageUrl: primaryImageUrl,
      history: history,
    );
  }

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return reference.toLowerCase().contains(needle) ||
        productName.toLowerCase().contains(needle) ||
        statusLabel.toLowerCase().contains(needle);
  }
}

class SupplierListingVariantModel {
  final String id;
  final String label;
  final String supplierSku;
  final String rate;
  final int availableQuantity;
  final String status;
  final String statusLabel;

  const SupplierListingVariantModel({
    this.id = '',
    this.label = '',
    this.supplierSku = '',
    this.rate = '',
    this.availableQuantity = 0,
    this.status = '',
    this.statusLabel = '',
  });

  factory SupplierListingVariantModel.fromJson(Map<String, dynamic> json) {
    final rate = json['supplier_rate'];
    return SupplierListingVariantModel(
      id: (json['id'] ?? '').toString(),
      label: (json['variant_label'] ?? '').toString(),
      supplierSku: (json['supplier_sku'] ?? '').toString(),
      rate: rate is Map
          ? (rate['formatted'] ?? rate['amount'] ?? '').toString()
          : rate?.toString() ?? '',
      availableQuantity: json['available_quantity'] is num
          ? (json['available_quantity'] as num).toInt()
          : int.tryParse(json['available_quantity']?.toString() ?? '') ?? 0,
      status: (json['status'] ?? '').toString(),
      statusLabel: (json['status_label'] ?? json['status'] ?? '').toString(),
    );
  }
}

class SupplierListingHistoryModel {
  final String previousStatus;
  final String newStatus;
  final String reason;
  final String changedAt;

  const SupplierListingHistoryModel({
    this.previousStatus = '',
    this.newStatus = '',
    this.reason = '',
    this.changedAt = '',
  });

  factory SupplierListingHistoryModel.fromJson(Map<String, dynamic> json) =>
      SupplierListingHistoryModel(
        previousStatus: (json['previous_status'] ?? '').toString(),
        newStatus: (json['new_status'] ?? '').toString(),
        reason: (json['reason'] ?? '').toString(),
        changedAt: (json['changed_at'] ?? '').toString(),
      );
}
