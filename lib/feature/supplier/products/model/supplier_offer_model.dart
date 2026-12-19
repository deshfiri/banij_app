import '../../dashboard/model/supplier_dashboard_model.dart';

class SupplierOfferPageModel {
  final List<SupplierOfferModel> offers;
  final Map<String, dynamic> links;
  final Map<String, dynamic> meta;
  final int? currentPage;
  final int? lastPage;

  const SupplierOfferPageModel({
    this.offers = const [],
    this.links = const {},
    this.meta = const {},
    this.currentPage,
    this.lastPage,
  });

  factory SupplierOfferPageModel.fromJson(Map<String, dynamic> json) {
    final rows = json['data'] is List ? json['data'] as List : const [];
    final links = json['links'] is Map
        ? Map<String, dynamic>.from(json['links'] as Map)
        : const <String, dynamic>{};
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};

    return SupplierOfferPageModel(
      offers: rows
          .whereType<Map>()
          .map(
            (row) => SupplierOfferModel.fromJson(
              Map<String, dynamic>.from(row),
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
    final next = links['next']?.toString() ?? '';
    if (next.isNotEmpty) return true;
    return currentPage != null &&
        lastPage != null &&
        currentPage! < lastPage!;
  }
}

class SupplierOfferModel {
  final String id;
  final String reference;
  final String productName;
  final String productSlug;
  final String bpc;
  final String image;
  final String variantLabel;
  final String variantSku;
  final String status;
  final String statusLabel;
  final bool isPreferred;
  final SupplierMoney? supplierRate;
  final String supplyMode;
  final String supplyModeLabel;
  final int availableQuantity;
  final int fulfilmentCapacity;
  final int leadTimeDays;
  final String origin;
  final String originLabel;
  final String updatedAt;
  final List<SupplierOfferRateHistoryModel> rateHistory;

  const SupplierOfferModel({
    this.id = '',
    this.reference = '',
    this.productName = '',
    this.productSlug = '',
    this.bpc = '',
    this.image = '',
    this.variantLabel = '',
    this.variantSku = '',
    this.status = '',
    this.statusLabel = '',
    this.isPreferred = false,
    this.supplierRate,
    this.supplyMode = '',
    this.supplyModeLabel = '',
    this.availableQuantity = 0,
    this.fulfilmentCapacity = 0,
    this.leadTimeDays = 0,
    this.origin = '',
    this.originLabel = '',
    this.updatedAt = '',
    this.rateHistory = const [],
  });

  factory SupplierOfferModel.fromJson(Map<String, dynamic> json) {
    final variant = json['variant'] is Map
        ? Map<String, dynamic>.from(json['variant'] as Map)
        : const <String, dynamic>{};
    final history = json['rate_history'] is List
        ? json['rate_history'] as List
        : const [];

    return SupplierOfferModel(
      id: (json['id'] ?? '').toString(),
      reference: (json['reference'] ?? '').toString(),
      productName: (json['product_name'] ?? '').toString(),
      productSlug: (json['product_slug'] ?? '').toString(),
      bpc: (json['bpc'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      variantLabel: (variant['label'] ?? '').toString(),
      variantSku: (variant['sku'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      statusLabel: (json['status_label'] ?? json['status'] ?? '').toString(),
      isPreferred: json['is_preferred'] == true,
      supplierRate: SupplierMoney.fromJson(json['supplier_rate']),
      supplyMode: (json['supply_mode'] ?? '').toString(),
      supplyModeLabel:
          (json['supply_mode_label'] ?? json['supply_mode'] ?? '').toString(),
      availableQuantity: _toInt(json['available_quantity']) ?? 0,
      fulfilmentCapacity: _toInt(json['fulfilment_capacity']) ?? 0,
      leadTimeDays: _toInt(json['lead_time_days']) ?? 0,
      origin: (json['origin'] ?? '').toString(),
      originLabel: (json['origin_label'] ?? json['origin'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? '').toString(),
      rateHistory: history
          .whereType<Map>()
          .map(
            (item) => SupplierOfferRateHistoryModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
    );
  }

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return productName.toLowerCase().contains(needle) ||
        productSlug.toLowerCase().contains(needle) ||
        reference.toLowerCase().contains(needle) ||
        bpc.toLowerCase().contains(needle) ||
        variantLabel.toLowerCase().contains(needle) ||
        variantSku.toLowerCase().contains(needle);
  }
}

class SupplierOfferRateHistoryModel {
  final String rate;
  final String effectiveAt;

  const SupplierOfferRateHistoryModel({
    this.rate = '',
    this.effectiveAt = '',
  });

  factory SupplierOfferRateHistoryModel.fromJson(Map<String, dynamic> json) {
    final value = json['supplier_rate'] ?? json['rate'];
    final rate = value is Map
        ? (value['formatted'] ?? value['amount'] ?? '').toString()
        : (value ?? '').toString();

    return SupplierOfferRateHistoryModel(
      rate: rate,
      effectiveAt:
          (json['effective_at'] ??
                  json['effective_from'] ??
                  json['created_at'] ??
                  json['updated_at'] ??
                  '')
              .toString(),
    );
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}
