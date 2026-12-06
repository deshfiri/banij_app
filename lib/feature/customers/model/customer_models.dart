/// Partner customers, as `GET /customers` and
/// `GET /customers/{source}/{customer}` send them. The app only displays
/// the money objects the server returns; it never adds up totals.
library;

import '../../partner_website/model/partner_website_models.dart' show FilterOption, Money;

String? _text(Object? value) {
  final s = value?.toString().trim();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

int? _int(Object? value) => value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

DateTime? _date(Object? value) => DateTime.tryParse(value?.toString() ?? '');

Map<String, dynamic> _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : const {};

/// The rows of a collection sent as a list, an object keyed by id, or a
/// paginated `{data: [...]}`.
List<Map<String, dynamic>> _items(Object? value) {
  final inner = value is Map && value['data'] is List ? value['data'] : value;
  final raw = inner is List ? inner : (inner is Map ? inner.values.toList() : const []);
  return raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
}

/// A money object, or a bare amount the server sent as a number or text.
Money? _money(Object? value) {
  if (value is Map) return Money.fromJson(value);
  final amount = _text(value);
  return amount == null ? null : Money(amount: amount);
}

/// The `source` values (a customer's `kind`).
abstract final class CustomerSource {
  /// Bought on one of the account's own storefronts.
  static const website = 'website';

  /// Bought on a connected store (an outside shop linked to the account).
  static const external = 'external';
}

/// The `audience` filter values.
abstract final class CustomerAudience {
  /// People with an account on the store (the API's default).
  static const registered = 'registered';
  static const guests = 'guests';
  static const all = 'all';

  static const values = [registered, guests, all];
}

/// One customer row: a person in one store. The same person in two stores
/// is two rows; the API never merges them.
class CustomerSummary {
  final String id;

  /// [CustomerSource.website] or [CustomerSource.external]; the detail
  /// path's `source`. Empty when the server named none.
  final String kind;
  final String kindLabel;
  final String? name;
  final String? phone;
  final String? email;

  /// The store's name.
  final String store;
  final int ordersCount;
  final Money? totalSpent;

  /// Null for a guest (no account on the store).
  final DateTime? registeredAt;
  final DateTime? lastOrderAt;

  const CustomerSummary({
    required this.id,
    this.kind = '',
    this.kindLabel = '',
    this.name,
    this.phone,
    this.email,
    this.store = '',
    this.ordersCount = 0,
    this.totalSpent,
    this.registeredAt,
    this.lastOrderAt,
  });

  factory CustomerSummary.fromJson(Map<String, dynamic> m) => CustomerSummary(
        id: _text(m['id']) ?? '',
        kind: (_text(m['kind']) ?? _text(m['source']) ?? '').toLowerCase(),
        kindLabel: _text(m['kind_label']) ?? _text(m['source_label']) ?? '',
        name: _text(m['name']),
        phone: _text(m['phone']) ?? _text(m['mobile']),
        email: _text(m['email']),
        store: _text(m['store']) ?? _text(_map(m['store'])['name']) ?? '',
        ordersCount: _int(m['orders_count']) ?? 0,
        totalSpent: _money(m['total_spent']),
        registeredAt: _date(m['registered_at']),
        lastOrderAt: _date(m['last_order_at']),
      );

  bool get isGuest => registeredAt == null;
  bool get isWebsite => kind == CustomerSource.website;

  /// The name, else the phone or email; null when the store kept none.
  String? get displayName => name ?? phone ?? email;

  /// Up to two letters for the avatar ("Rahim Uddin" → "RU"); empty
  /// without a name.
  String get initials {
    final words = (name ?? '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    String letter(String word) => String.fromCharCode(word.runes.first);
    return (letter(words.first) + (words.length > 1 ? letter(words.last) : '')).toUpperCase();
  }

  /// These values, with any that are missing taken from [fallback] (the
  /// detail's copy over the list row's).
  CustomerSummary withFallback(CustomerSummary fallback) => CustomerSummary(
        id: id.isNotEmpty ? id : fallback.id,
        kind: kind.isNotEmpty ? kind : fallback.kind,
        kindLabel: kindLabel.isNotEmpty ? kindLabel : fallback.kindLabel,
        name: name ?? fallback.name,
        phone: phone ?? fallback.phone,
        email: email ?? fallback.email,
        store: store.isNotEmpty ? store : fallback.store,
        ordersCount: ordersCount > 0 ? ordersCount : fallback.ordersCount,
        totalSpent: totalSpent ?? fallback.totalSpent,
        registeredAt: registeredAt ?? fallback.registeredAt,
        lastOrderAt: lastOrderAt ?? fallback.lastOrderAt,
      );
}

/// What the list was filtered by, as the server applied it.
class CustomerFilters {
  final String? search;
  final String? source;
  final String? store;
  final String audience;

  const CustomerFilters({this.search, this.source, this.store, this.audience = CustomerAudience.registered});

  factory CustomerFilters.fromJson(Object? json) {
    final m = _map(json);
    return CustomerFilters(
      search: _text(m['search']),
      source: _text(m['source']),
      store: _text(m['store']),
      audience: _text(m['audience']) ?? CustomerAudience.registered,
    );
  }
}

/// One page of `GET /customers` (25 to a page, most recent order first),
/// with the stores to filter by.
class CustomersPage {
  final List<CustomerSummary> customers;
  final List<FilterOption> stores;
  final CustomerFilters filters;
  final int currentPage;
  final int lastPage;
  final int? total;

  const CustomersPage({
    this.customers = const [],
    this.stores = const [],
    this.filters = const CustomerFilters(),
    this.currentPage = 1,
    this.lastPage = 1,
    this.total,
  });

  factory CustomersPage.fromJson(Map<String, dynamic> json) {
    final meta = _map(json['meta']);
    final currentPage = _int(meta['current_page']) ?? 1;
    return CustomersPage(
      customers: _items(json['data']).map(CustomerSummary.fromJson).toList(),
      stores: FilterOption.listFrom(json['stores']),
      filters: CustomerFilters.fromJson(json['filters']),
      currentPage: currentPage,
      lastPage: _int(meta['last_page']) ?? currentPage,
      total: _int(meta['total']),
    );
  }

  bool get hasMore => currentPage < lastPage;
}

/// One of the customer's orders in that store.
class CustomerOrder {
  final String id;
  final String reference;
  final String status;
  final String statusLabel;

  /// `success`, `warning`, `danger`, `info` or `neutral`.
  final String statusTone;
  final Money? total;
  final int? itemsCount;
  final DateTime? placedAt;

  const CustomerOrder({
    required this.id,
    required this.reference,
    this.status = '',
    this.statusLabel = '',
    this.statusTone = 'neutral',
    this.total,
    this.itemsCount,
    this.placedAt,
  });

  factory CustomerOrder.fromJson(Map<String, dynamic> m) {
    final status = (_text(m['status']) ?? '').toLowerCase();
    return CustomerOrder(
      id: _text(m['id']) ?? '',
      // Shown after a "#", so a leading one from the server is dropped.
      reference: (_text(m['reference']) ??
              _text(m['order_number']) ??
              _text(m['number']) ??
              _text(m['code']) ??
              _text(m['id']) ??
              '')
          .replaceFirst(RegExp(r'^#+'), ''),
      status: status,
      statusLabel: _text(m['status_label']) ?? _humanise(status),
      statusTone: (_text(m['status_tone']) ?? 'neutral').toLowerCase(),
      total: _money(m['total'] ?? m['grand_total'] ?? m['amount']),
      itemsCount: _int(m['items_count'] ?? m['quantity']),
      placedAt: _date(m['placed_at'] ?? m['ordered_at'] ?? m['created_at']),
    );
  }
}

/// `GET /customers/{source}/{customer}`: the customer and their orders in
/// that store. The server's shape is open, so the customer is read from
/// `data.customer` or `data` itself, and the orders from `data.orders`.
class CustomerDetail {
  final CustomerSummary customer;

  /// A saved address as one line; null when none was sent.
  final String? address;
  final List<CustomerOrder> orders;

  const CustomerDetail({required this.customer, this.address, this.orders = const []});

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    final person = data['customer'] is Map ? _map(data['customer']) : data;
    return CustomerDetail(
      customer: CustomerSummary.fromJson(person),
      address: _address(person['address'] ?? data['address']),
      orders: _items(data['orders']).map(CustomerOrder.fromJson).toList(),
    );
  }

  /// An address sent as text, or as an object of parts joined with commas.
  static String? _address(Object? value) {
    if (value is! Map) return _text(value);
    final m = _map(value);
    final text = _text(m['text']) ?? _text(m['full']);
    if (text != null) return text;
    final parts = [
      for (final key in const ['line1', 'line2', 'address', 'area', 'thana', 'city', 'district', 'division', 'postcode'])
        ?_text(m[key]),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }
}

String _humanise(String value) {
  final s = value.replaceAll('_', ' ').trim();
  return s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1);
}
