class SupplierListingBatchModel {
  final String id;
  final String reference;
  final String title;
  final int products;
  final String status;
  final String statusLabel;
  final String statusTone;
  final String submittedAt;
  final String updatedAt;
  final List<SupplierListingBatchItem> items;

  const SupplierListingBatchModel({
    this.id = '',
    required this.reference,
    required this.title,
    required this.products,
    required this.status,
    this.statusLabel = '',
    this.statusTone = '',
    this.submittedAt = '',
    required this.updatedAt,
    this.items = const [],
  });

  factory SupplierListingBatchModel.fromJson(Map<String, dynamic> json) {
    final title = json['title'] ?? json['name'];
    final status = json['status'] ?? json['status_label'] ?? 'draft';
    final reference =
        json['reference'] ?? json['reference_number'] ?? json['code'];
    final updated =
        json['updated_at'] ?? json['created_at'] ?? json['submitted_at'];
    final submitted = json['submitted_at'];
    final rawItems = json['entries'] is List
        ? json['entries'] as List
        : json['products'] is List
        ? json['products'] as List
        : json['items'] is List
        ? json['items'] as List
        : json['listings'] is List
        ? json['listings'] as List
        : const [];
    final items = rawItems
        .whereType<Map>()
        .map(
          (item) => SupplierListingBatchItem.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList(growable: false);

    var productCount = _toInt(json['item_count']) ?? 0;
    final productsValue =
        json['entries'] ??
        json['products'] ??
        json['items'] ??
        json['listings'];
    if (json['item_count'] == null && productsValue is num) {
      productCount = productsValue.toInt();
    } else if (json['item_count'] == null && productsValue is List) {
      productCount = productsValue.length;
    } else if (json['item_count'] == null &&
        json['products_count'] != null) {
      productCount = _toInt(json['products_count']) ?? 0;
    }

    return SupplierListingBatchModel(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      reference: reference?.toString() ?? '',
      title: title?.toString().trim().isNotEmpty == true
          ? title.toString()
          : 'Untitled batch',
      products: productCount,
      status: status.toString(),
      statusLabel: (json['status_label'] ?? status).toString(),
      statusTone: (json['status_tone'] ?? '').toString(),
      submittedAt: submitted?.toString() ?? '',
      updatedAt: updated?.toString() ?? '',
      items: items,
    );
  }

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return reference.toLowerCase().contains(needle) ||
        title.toLowerCase().contains(needle) ||
        status.toLowerCase().contains(needle);
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

class SupplierListingBatchItem {
  final String id;
  final String name;
  final String status;
  final String statusLabel;
  final String reference;
  final String? imageUrl;
  final String description;
  final List<SupplierListingBatchVariant> variants;
  final String supplyModeLabel;

  const SupplierListingBatchItem({
    this.id = '',
    this.name = '',
    this.status = '',
    this.statusLabel = '',
    this.reference = '',
    this.imageUrl,
    this.description = '',
    this.variants = const [],
    this.supplyModeLabel = '',
  });

  factory SupplierListingBatchItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'] as Map)
        : const <String, dynamic>{};
    final image =
        json['image'] ??
        json['image_url'] ??
        product['image'] ??
        product['image_url'] ??
        product['thumbnail'];
    final status = json['status']?.toString() ?? '';
    final variantsJson = json['items'] is List
        ? json['items'] as List
        : const [];
    final variants = variantsJson
        .whereType<Map>()
        .map(
          (variant) => SupplierListingBatchVariant.fromJson(
            Map<String, dynamic>.from(variant),
          ),
        )
        .toList(growable: false);
    final mediaJson = json['media'] is List ? json['media'] as List : const [];
    String? imageUrl;
    final orderedMedia = mediaJson.whereType<Map>().toList()
      ..sort((a, b) {
        final aPrimary =
            (a['role'] ?? '').toString().toLowerCase() == 'primary';
        final bPrimary =
            (b['role'] ?? '').toString().toLowerCase() == 'primary';
        if (aPrimary == bPrimary) return 0;
        return aPrimary ? -1 : 1;
      });
    for (final media in orderedMedia) {
      final map = Map<String, dynamic>.from(media);
      final rawUrl = (map['download_url'] ?? map['url'] ?? map['image_url'])
          ?.toString();
      if (rawUrl == null || rawUrl.isEmpty) continue;
      imageUrl = rawUrl;
      break;
    }

    return SupplierListingBatchItem(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      name:
          (json['product_name'] ??
                  json['name'] ??
                  json['title'] ??
                  product['name'] ??
                  product['title'] ??
                  'Product')
              .toString(),
      status: status,
      statusLabel: (json['status_label'] ?? status).toString(),
      reference: (json['reference'] ?? json['bpc_reference'] ?? '').toString(),
      imageUrl: imageUrl ?? image?.toString(),
      description: (json['description'] ?? product['description'] ?? '')
          .toString(),
      variants: variants,
      supplyModeLabel: variants.isNotEmpty
          ? variants.first.supplyModeLabel
          : '',
    );
  }
}

class SupplierListingBatchVariant {
  final String id;
  final String label;
  final String supplierSku;
  final String rate;
  final String quantity;
  final String status;
  final String statusLabel;
  final String supplyModeLabel;

  const SupplierListingBatchVariant({
    this.id = '',
    this.label = '',
    this.supplierSku = '',
    this.rate = '',
    this.quantity = '',
    this.status = '',
    this.statusLabel = '',
    this.supplyModeLabel = '',
  });

  factory SupplierListingBatchVariant.fromJson(Map<String, dynamic> json) {
    final rate = json['supplier_rate'];
    return SupplierListingBatchVariant(
      id: (json['id'] ?? '').toString(),
      label: (json['variant_label'] ?? '').toString(),
      supplierSku: (json['supplier_sku'] ?? '').toString(),
      rate: rate is Map
          ? (rate['formatted'] ?? rate['amount'] ?? '').toString()
          : rate?.toString() ?? '',
      quantity: (json['available_quantity'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      statusLabel: (json['status_label'] ?? json['status'] ?? '').toString(),
      supplyModeLabel: (json['supply_mode_label'] ?? 'Ready stock').toString(),
    );
  }
}
