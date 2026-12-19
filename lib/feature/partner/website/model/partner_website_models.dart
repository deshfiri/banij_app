/// Partner website data, as the mobile API sends it (see
/// MOBILE_PARTNER_WEBSITES). The app only displays the money objects the
/// server returns; it never calculates prices, totals or profit.
library;

String? _text(Object? value) {
  final s = value?.toString().trim();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

bool _bool(Object? value) => value == true || value == 1 || value == '1' || value == 'true';

int? _int(Object? value) => value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

DateTime? _date(Object? value) => DateTime.tryParse(value?.toString() ?? '');

Map<String, dynamic> _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : const {};

/// The items of a collection the API may send as a list or as an object
/// keyed by id.
List<Map<String, dynamic>> _items(Object? value) {
  final raw = value is List ? value : (value is Map ? value.values.toList() : const []);
  return raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
}

/// `{amount, currency, formatted}` from the server.
class Money {
  final String amount;
  final String currency;
  final String formatted;

  const Money({required this.amount, this.currency = 'BDT', this.formatted = ''});

  static Money? fromJson(Object? json) {
    if (json is! Map) return null;
    final amount = _text(json['amount']);
    if (amount == null && _text(json['formatted']) == null) return null;
    return Money(
      amount: amount ?? '',
      currency: _text(json['currency']) ?? 'BDT',
      formatted: _text(json['formatted']) ?? '',
    );
  }

  /// The server's text ("৳1,250.00"), else the amount with a Taka sign.
  String get display => formatted.isNotEmpty ? formatted : (currency == 'BDT' ? '৳$amount' : '$currency $amount');
}

/// Permissions in a response (`can`). Hide what is false.
class WebsiteCan {
  final bool pay;
  final bool manage;

  const WebsiteCan({this.pay = false, this.manage = false});

  factory WebsiteCan.fromJson(Object? json) {
    final m = _map(json);
    return WebsiteCan(pay: _bool(m['pay']), manage: _bool(m['manage']));
  }
}

/// One charge on a website (setup, deposit, domain, hosting…).
class WebsiteCharge {
  final String id;
  final String typeLabel;
  final String status;
  final String statusLabel;
  final Money? amount;
  final DateTime? dueAt;
  final DateTime? paidAt;

  const WebsiteCharge({
    required this.id,
    required this.typeLabel,
    required this.status,
    required this.statusLabel,
    this.amount,
    this.dueAt,
    this.paidAt,
  });

  factory WebsiteCharge.fromJson(Map<String, dynamic> json) => WebsiteCharge(
        id: _text(json['id']) ?? '',
        typeLabel: _text(json['type_label']) ?? _text(json['type']) ?? 'Charge',
        status: (_text(json['status']) ?? '').toLowerCase(),
        statusLabel: _text(json['status_label']) ?? _text(json['status']) ?? '',
        amount: Money.fromJson(json['amount']),
        dueAt: _date(json['due_at']),
        paidAt: _date(json['paid_at']),
      );

  /// Still to pay: not paid, waived or cancelled.
  bool get isOutstanding =>
      paidAt == null && !RegExp('paid|settled|waived|cancel|void|refund').hasMatch(status);
}

/// A domain term (renewable from the wallet).
class WebsiteDomain {
  final String id;
  final String domain;
  final String status;
  final String statusLabel;
  final DateTime? registeredAt;
  final DateTime? expiresAt;
  final int? daysRemaining;
  final bool autoRenew;
  final Money? fee;
  final String? routingLabel;

  const WebsiteDomain({
    required this.id,
    required this.domain,
    required this.status,
    required this.statusLabel,
    this.registeredAt,
    this.expiresAt,
    this.daysRemaining,
    this.autoRenew = false,
    this.fee,
    this.routingLabel,
  });

  factory WebsiteDomain.fromJson(Map<String, dynamic> json) => WebsiteDomain(
        id: _text(json['id']) ?? '',
        domain: _text(json['domain']) ?? '',
        status: (_text(json['status']) ?? '').toLowerCase(),
        statusLabel: _text(json['status_label']) ?? _text(json['status']) ?? '',
        registeredAt: _date(json['registered_at']),
        expiresAt: _date(json['expires_at']),
        daysRemaining: _int(json['days_remaining']),
        autoRenew: _bool(json['auto_renew']),
        fee: Money.fromJson(json['fee']),
        routingLabel: _text(json['routing_status_label']),
      );
}

/// A hosting term (renewable from the wallet).
class WebsiteHosting {
  final String id;
  final String plan;
  final String status;
  final String statusLabel;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final int? daysRemaining;
  final bool autoRenew;
  final Money? fee;

  const WebsiteHosting({
    required this.id,
    required this.plan,
    required this.status,
    required this.statusLabel,
    this.startedAt,
    this.expiresAt,
    this.daysRemaining,
    this.autoRenew = false,
    this.fee,
  });

  factory WebsiteHosting.fromJson(Map<String, dynamic> json) => WebsiteHosting(
        id: _text(json['id']) ?? '',
        plan: _text(json['plan']) ?? 'Hosting',
        status: (_text(json['status']) ?? '').toLowerCase(),
        statusLabel: _text(json['status_label']) ?? _text(json['status']) ?? '',
        startedAt: _date(json['started_at']),
        expiresAt: _date(json['expires_at']),
        daysRemaining: _int(json['days_remaining']),
        autoRenew: _bool(json['auto_renew']),
        fee: Money.fromJson(json['fee']),
      );
}

/// One status change in the website's history.
class WebsiteStatusChange {
  final String label;
  final DateTime? changedAt;
  final String? note;

  const WebsiteStatusChange({required this.label, this.changedAt, this.note});

  factory WebsiteStatusChange.fromJson(Map<String, dynamic> json) => WebsiteStatusChange(
        label: _text(json['new_status_label']) ?? _text(json['new_status']) ?? '',
        changedAt: _date(json['changed_at']),
        note: _text(json['note']),
      );
}

/// `GET /websites/{website}`: the website with its charges, terms,
/// connection and history, plus the wallet balance and permissions.
class WebsiteDetail {
  final String id;
  final String name;
  final String host;
  final String status;
  final String statusLabel;
  final bool isLive;
  final String? healthLabel;
  final DateTime? lastSyncedAt;
  final DateTime? apiConnectedAt;
  final String? maintenanceMessage;
  final String? suspensionReason;
  final List<WebsiteCharge> charges;
  final List<WebsiteDomain> domains;
  final List<WebsiteHosting> hostings;
  final List<WebsiteStatusChange> history;
  final Money? walletAvailable;
  final WebsiteCan can;

  const WebsiteDetail({
    required this.id,
    required this.name,
    required this.host,
    required this.status,
    required this.statusLabel,
    this.isLive = false,
    this.healthLabel,
    this.lastSyncedAt,
    this.apiConnectedAt,
    this.maintenanceMessage,
    this.suspensionReason,
    this.charges = const [],
    this.domains = const [],
    this.hostings = const [],
    this.history = const [],
    this.walletAvailable,
    this.can = const WebsiteCan(),
  });

  /// From a response `{data, wallet?, can?}`. Write responses carry only
  /// `data`: pass the [previous] detail to keep its wallet and permissions.
  factory WebsiteDetail.fromJson(Map<String, dynamic> json, {WebsiteDetail? previous}) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    final connection = _map(data['connection']);
    final lifecycle = _map(data['lifecycle']);
    final wallet = json['wallet'] is Map ? _map(json['wallet']) : null;
    return WebsiteDetail(
      id: _text(data['id']) ?? previous?.id ?? '',
      name: _text(data['name']) ?? _text(data['host']) ?? previous?.name ?? 'Website',
      host: _text(data['host']) ?? _text(data['domain']) ?? previous?.host ?? '',
      status: (_text(data['status']) ?? '').toLowerCase(),
      statusLabel: _text(data['status_label']) ?? _text(data['status']) ?? '',
      isLive: _bool(data['is_live']),
      healthLabel: _text(connection['health_label']) ?? _text(data['connection_health']),
      lastSyncedAt: _date(connection['last_synced_at'] ?? data['last_synced_at']),
      apiConnectedAt: _date(connection['api_connected_at']),
      maintenanceMessage: _text(lifecycle['maintenance_message']),
      suspensionReason: _text(lifecycle['suspension_reason']),
      charges: _items(data['charges']).map(WebsiteCharge.fromJson).toList(),
      domains: _items(data['domains']).map(WebsiteDomain.fromJson).toList(),
      hostings: _items(data['hostings']).map(WebsiteHosting.fromJson).toList(),
      history: _items(data['history']).map(WebsiteStatusChange.fromJson).toList(),
      walletAvailable: wallet != null ? Money.fromJson(wallet['available']) : previous?.walletAvailable,
      can: json['can'] is Map ? WebsiteCan.fromJson(json['can']) : (previous?.can ?? const WebsiteCan()),
    );
  }

  bool get inMaintenance => status == 'maintenance';
  List<WebsiteCharge> get outstandingCharges => charges.where((c) => c.isOutstanding).toList();
}

/// What a selection's price may be (`terms`).
class PricingTerms {
  final bool allowsUserPricing;
  final Money? minimum;
  final Money? maximum;
  final Money? suggested;
  final Set<String> lockedFields;

  const PricingTerms({
    this.allowsUserPricing = true,
    this.minimum,
    this.maximum,
    this.suggested,
    this.lockedFields = const {},
  });

  factory PricingTerms.fromJson(Object? json) {
    final m = _map(json);
    final locked = m['locked_fields'];
    return PricingTerms(
      allowsUserPricing: m.containsKey('allows_user_pricing') ? _bool(m['allows_user_pricing']) : true,
      minimum: Money.fromJson(m['minimum']),
      maximum: Money.fromJson(m['maximum']),
      suggested: Money.fromJson(m['suggested']),
      lockedFields: {
        if (locked is List) ...locked.map((e) => e.toString()),
        if (locked is Map) ...locked.entries.where((e) => _bool(e.value)).map((e) => e.key.toString()),
      },
    );
  }

  bool isLocked(String field) => lockedFields.contains(field) || (field == 'price' && !allowsUserPricing);

  /// "৳1,000.00 – ৳1,500.00", or one bound, or null.
  String? get rangeText {
    final min = minimum?.display, max = maximum?.display;
    if (min != null && max != null) return '$min – $max';
    if (min != null) return '≥ $min';
    if (max != null) return '≤ $max';
    return null;
  }
}

/// A category placement on a selection.
class CategoryRef {
  final String id;
  final String name;

  const CategoryRef({required this.id, required this.name});
}

/// A catalogue product chosen for a website (a "selection").
class WebsiteProduct {
  final String id;
  final String productId;
  final String name;
  final String sku;
  final String? imageUrl;
  final String status; // selected / published / unpublished
  final String statusLabel;
  final String syncStatus;
  final String? syncLabel;
  final String? syncError;
  final DateTime? lastSyncedAt;
  final Money? price;
  final Money? promotionalPrice;
  final DateTime? promotionStartsAt;
  final DateTime? promotionEndsAt;
  final bool promotionApplies;
  final String? promoTitle;
  final String? marketingDescription;
  final bool isFeatured;
  final int displayOrder;
  final CategoryRef? category;
  final PricingTerms terms;

  const WebsiteProduct({
    required this.id,
    required this.productId,
    required this.name,
    required this.sku,
    this.imageUrl,
    required this.status,
    required this.statusLabel,
    this.syncStatus = '',
    this.syncLabel,
    this.syncError,
    this.lastSyncedAt,
    this.price,
    this.promotionalPrice,
    this.promotionStartsAt,
    this.promotionEndsAt,
    this.promotionApplies = false,
    this.promoTitle,
    this.marketingDescription,
    this.isFeatured = false,
    this.displayOrder = 0,
    this.category,
    this.terms = const PricingTerms(),
  });

  factory WebsiteProduct.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map && !json.containsKey('product') ? _map(json['data']) : json;
    final product = _map(data['product']);
    final category = _map(data['category']);
    final image = product['image'];
    return WebsiteProduct(
      id: _text(data['id']) ?? '',
      productId: _text(product['id']) ?? '',
      name: _text(product['name']) ?? 'Product',
      sku: _text(product['sku']) ?? '',
      imageUrl: image is Map ? _text(image['url']) : _text(image),
      status: (_text(data['status']) ?? '').toLowerCase(),
      statusLabel: _text(data['status_label']) ?? _text(data['status']) ?? '',
      syncStatus: (_text(data['sync_status']) ?? '').toLowerCase(),
      syncLabel: _text(data['sync_label']),
      syncError: _text(data['sync_error']),
      lastSyncedAt: _date(data['last_synced_at']),
      price: Money.fromJson(data['price']),
      promotionalPrice: Money.fromJson(data['promotional_price']),
      promotionStartsAt: _date(data['promotion_starts_at']),
      promotionEndsAt: _date(data['promotion_ends_at']),
      promotionApplies: _bool(data['promotion_applies']),
      promoTitle: _text(data['promo_title']),
      marketingDescription: _text(data['marketing_description']),
      isFeatured: _bool(data['is_featured']),
      displayOrder: _int(data['display_order']) ?? 0,
      category: _text(category['id']) == null
          ? null
          : CategoryRef(id: _text(category['id'])!, name: _text(category['name']) ?? ''),
      terms: PricingTerms.fromJson(data['terms']),
    );
  }

  bool get isPublished => status == 'published';
}

/// The package's limit on products on sale (`publishing`).
class PublishingAllowance {
  /// Null when unlimited.
  final int? limit;
  final int used;
  final int? remaining;

  const PublishingAllowance({this.limit, this.used = 0, this.remaining});

  factory PublishingAllowance.fromJson(Object? json) {
    final m = _map(json);
    return PublishingAllowance(limit: _int(m['limit']), used: _int(m['used']) ?? 0, remaining: _int(m['remaining']));
  }

  bool get isFull => limit != null && (remaining ?? 1) <= 0;
}

/// A `{value, label}` filter option.
class FilterOption {
  final String value;
  final String label;

  const FilterOption(this.value, this.label);

  static List<FilterOption> listFrom(Object? json) => [
        for (final m in _items(json))
          if (_text(m['value']) != null) FilterOption(_text(m['value'])!, _text(m['label']) ?? _text(m['value'])!),
      ];
}

/// One page of `GET /websites/{website}/products`.
class WebsiteProductsPage {
  final List<WebsiteProduct> products;
  final PublishingAllowance publishing;
  final List<FilterOption> statuses;
  final int currentPage;
  final int lastPage;
  final int? total;

  const WebsiteProductsPage({
    this.products = const [],
    this.publishing = const PublishingAllowance(),
    this.statuses = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total,
  });

  factory WebsiteProductsPage.fromJson(Map<String, dynamic> json) {
    final meta = _map(json['meta']);
    return WebsiteProductsPage(
      products: _items(json['data']).map(WebsiteProduct.fromJson).toList(),
      publishing: PublishingAllowance.fromJson(json['publishing']),
      statuses: FilterOption.listFrom(json['statuses']),
      currentPage: _int(meta['current_page']) ?? 1,
      lastPage: _int(meta['last_page']) ?? 1,
      total: _int(meta['total']),
    );
  }

  bool get hasMore => currentPage < lastPage;
}

/// A storefront category.
class WebsiteCategory {
  final String id;
  final String name;
  final int position;
  final bool isActive;
  final int productsCount;

  const WebsiteCategory({
    required this.id,
    required this.name,
    this.position = 0,
    this.isActive = true,
    this.productsCount = 0,
  });

  factory WebsiteCategory.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    return WebsiteCategory(
      id: _text(data['id']) ?? '',
      name: _text(data['name']) ?? '',
      position: _int(data['position']) ?? 0,
      isActive: data.containsKey('is_active') ? _bool(data['is_active']) : true,
      productsCount: _int(data['products_count']) ?? 0,
    );
  }

  static List<WebsiteCategory> listFrom(Map<String, dynamic> json) =>
      _items(json['data']).map(WebsiteCategory.fromJson).toList();
}

/// A product card from `GET /catalog/dropshipping`.
class DropshippingProduct {
  final String slug;
  final String name;
  final String sku;
  final String? category;
  final String? imageUrl;
  final Money? suggestedPrice;
  final Money? minimumPrice;
  final Money? maximumPrice;

  const DropshippingProduct({
    required this.slug,
    required this.name,
    required this.sku,
    this.category,
    this.imageUrl,
    this.suggestedPrice,
    this.minimumPrice,
    this.maximumPrice,
  });

  factory DropshippingProduct.fromJson(Map<String, dynamic> json) {
    final partner = _map(json['partner_selling']);
    final image = json['image'];
    return DropshippingProduct(
      slug: _text(json['slug']) ?? '',
      name: _text(json['name']) ?? 'Product',
      sku: _text(json['sku']) ?? '',
      category: _text(json['category']),
      imageUrl: image is Map ? _text(image['url']) : _text(image),
      suggestedPrice: Money.fromJson(partner['suggested_selling_price']),
      minimumPrice: Money.fromJson(partner['minimum_selling_price']),
      maximumPrice: Money.fromJson(partner['maximum_selling_price']),
    );
  }
}

/// One page of `GET /catalog/dropshipping`.
class DropshippingPage {
  final List<DropshippingProduct> products;
  final int currentPage;
  final int lastPage;

  const DropshippingPage({this.products = const [], this.currentPage = 1, this.lastPage = 1});

  factory DropshippingPage.fromJson(Map<String, dynamic> json) {
    final meta = _map(json['meta']);
    return DropshippingPage(
      products: _items(json['data']).map(DropshippingProduct.fromJson).toList(),
      currentPage: _int(meta['current_page']) ?? 1,
      lastPage: _int(meta['last_page']) ?? 1,
    );
  }

  bool get hasMore => currentPage < lastPage;
}

/// What `GET /catalog/dropshipping/{slug}` adds: the id to select it with,
/// and whether each of the partner's websites already sells it.
class DropshippingDetail {
  final String publicId;
  final bool canPublish;
  final Map<String, bool> selectedOnWebsite;

  const DropshippingDetail({required this.publicId, this.canPublish = true, this.selectedOnWebsite = const {}});

  factory DropshippingDetail.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    return DropshippingDetail(
      publicId: _text(data['public_id']) ?? '',
      canPublish: data.containsKey('can_publish') ? _bool(data['can_publish']) : true,
      selectedOnWebsite: {
        for (final w in _items(data['websites']))
          if (_text(w['id']) != null) _text(w['id'])!: _bool(w['selected']),
      },
    );
  }
}
