import 'partner_website_models.dart' show FilterOption, Money;

/// Website orders (step 7 of the partner websites guide): what customers
/// ordered on the storefront. Parsing is lenient: the parts the API leaves
/// open (`history`, `returns`, `returnable.lines`, `confirmation`) are read
/// from the likely keys, and anything missing is simply not shown.

/// `cod` (paid on delivery) or `online`.
abstract final class OrderPaymentMethod {
  static const cod = 'cod';
  static const online = 'online';
}

/// One row of `GET /websites/{website}/orders`.
class WebsiteOrderSummary {
  final String id;
  final String reference;
  final String? storefrontReference;
  final String? customer;
  final String status;
  final String statusLabel;

  /// `success`, `warning`, `danger`, `neutral` or `info`.
  final String statusTone;
  final String? paymentState;
  final String paymentMethod;
  final Money? total;
  final DateTime? placedAt;

  const WebsiteOrderSummary({
    required this.id,
    required this.reference,
    this.storefrontReference,
    this.customer,
    this.status = '',
    this.statusLabel = '',
    this.statusTone = 'neutral',
    this.paymentState,
    this.paymentMethod = OrderPaymentMethod.cod,
    this.total,
    this.placedAt,
  });

  factory WebsiteOrderSummary.fromJson(Map<String, dynamic> m) => WebsiteOrderSummary(
        id: _text(m['id']) ?? '',
        reference: _text(m['reference']) ?? _text(m['id']) ?? '',
        storefrontReference: _text(m['storefront_reference']),
        customer: _text(m['customer']) ?? _text(_map(m['customer_details'])['name']),
        status: (_text(m['status']) ?? '').toLowerCase(),
        statusLabel: _text(m['status_label']) ?? _humanise(_text(m['status']) ?? ''),
        statusTone: (_text(m['status_tone']) ?? 'neutral').toLowerCase(),
        paymentState: _text(m['payment_state'])?.toLowerCase(),
        paymentMethod: (_text(m['payment_method']) ?? OrderPaymentMethod.cod).toLowerCase(),
        total: Money.fromJson(m['total']),
        placedAt: _date(m['placed_at']),
      );

  bool get isCod => paymentMethod == OrderPaymentMethod.cod;
}

/// One page of the order list, with the status filters the API offers.
class WebsiteOrdersPage {
  final List<WebsiteOrderSummary> orders;
  final List<FilterOption> statuses;
  final String? websiteName;
  final int currentPage;
  final int lastPage;
  final int? total;

  const WebsiteOrdersPage({
    this.orders = const [],
    this.statuses = const [],
    this.websiteName,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total,
  });

  factory WebsiteOrdersPage.fromJson(Map<String, dynamic> json) {
    final meta = _map(json['meta']);
    return WebsiteOrdersPage(
      orders: _items(json['data']).map(WebsiteOrderSummary.fromJson).toList(),
      statuses: FilterOption.listFrom(json['statuses']),
      websiteName: _text(_map(json['website'])['name']),
      currentPage: _int(meta['current_page']) ?? 1,
      lastPage: _int(meta['last_page']) ?? 1,
      total: _int(meta['total']),
    );
  }

  bool get hasMore => currentPage < lastPage;
}

/// A label with a tone: an order track, a parcel or a return's state.
class OrderTone {
  final String label;
  final String tone;

  const OrderTone(this.label, this.tone);

  static OrderTone? fromJson(Object? json) {
    final m = _map(json);
    final label = _text(m['label']) ?? _text(m['status_label']);
    if (label == null) return null;
    return OrderTone(label, (_text(m['tone']) ?? _text(m['status_tone']) ?? 'neutral').toLowerCase());
  }
}

class OrderCustomer {
  final String? name;
  final String? mobile;
  final String? email;
  final bool isGuest;

  const OrderCustomer({this.name, this.mobile, this.email, this.isGuest = false});

  factory OrderCustomer.fromJson(Object? json, {String? fallbackName}) {
    final m = _map(json);
    return OrderCustomer(
      name: _text(m['name']) ?? fallbackName,
      mobile: _text(m['mobile']) ?? _text(m['phone']),
      email: _text(m['email']),
      isGuest: _bool(m['is_guest']),
    );
  }
}

/// A shipping or billing address as display lines. The API sends a free
/// object, so the usual keys are read in order and anything else is kept.
class OrderAddress {
  final String? name;
  final String? phone;
  final List<String> lines;

  const OrderAddress({this.name, this.phone, this.lines = const []});

  static const _order = [
    'line1', 'address_line_1', 'address_line1', 'address', 'street', 'line2', 'address_line_2', 'address_line2',
    'area', 'thana', 'upazila', 'city', 'district', 'division', 'state', 'postcode', 'postal_code', 'zip', 'country',
  ];
  static const _skip = {'name', 'full_name', 'recipient', 'phone', 'mobile', 'email', 'id', 'type', 'is_default'};

  static OrderAddress? fromJson(Object? json) {
    if (json is String) return _text(json) == null ? null : OrderAddress(lines: [json.trim()]);
    final m = _map(json);
    if (m.isEmpty) return null;
    final lines = <String>[];
    void add(Object? v) {
      final t = _text(v);
      if (t != null && !lines.contains(t)) lines.add(t);
    }

    for (final key in _order) {
      add(m[key]);
    }
    for (final entry in m.entries) {
      if (_order.contains(entry.key) || _skip.contains(entry.key) || entry.value is Map || entry.value is List) continue;
      add(entry.value);
    }
    final name = _text(m['name']) ?? _text(m['full_name']) ?? _text(m['recipient']);
    final phone = _text(m['phone']) ?? _text(m['mobile']);
    if (lines.isEmpty && name == null && phone == null) return null;
    return OrderAddress(name: name, phone: phone, lines: lines);
  }

  String get text => lines.join(', ');
}

class OrderLine {
  final String id;
  final String name;
  final String sku;
  final String? variant;
  final int quantity;
  final Money? unitPrice;
  final Money? total;

  /// `active`, `committed`, `released` or `expired` (stock held for it).
  final String? reservationStatus;
  final DateTime? reservationExpiresAt;

  const OrderLine({
    required this.id,
    required this.name,
    this.sku = '',
    this.variant,
    this.quantity = 1,
    this.unitPrice,
    this.total,
    this.reservationStatus,
    this.reservationExpiresAt,
  });

  factory OrderLine.fromJson(Map<String, dynamic> m) {
    final reservation = _map(m['reservation']);
    return OrderLine(
      id: _text(m['id']) ?? _text(m['sku']) ?? '',
      name: _text(m['name']) ?? _text(m['product_name']) ?? _text(m['sku']) ?? '',
      sku: _text(m['sku']) ?? '',
      variant: _text(m['variant']),
      quantity: _int(m['quantity']) ?? 1,
      unitPrice: Money.fromJson(m['unit_price']),
      total: Money.fromJson(m['total']),
      reservationStatus: _text(reservation['status'])?.toLowerCase(),
      reservationExpiresAt: _date(reservation['expires_at']),
    );
  }
}

class ShipmentEvent {
  final String code;
  final String? description;
  final DateTime? at;

  const ShipmentEvent({required this.code, this.description, this.at});

  factory ShipmentEvent.fromJson(Map<String, dynamic> m) => ShipmentEvent(
        code: _text(m['code']) ?? '',
        description: _text(m['description']),
        at: _date(m['at']),
      );

  String get label => description ?? _humanise(code);
}

/// One parcel: who carries it, its tracking number and what the courier
/// has reported.
class OrderShipment {
  final String reference;
  final String courier;
  final String? trackingNumber;
  final String statusLabel;
  final String statusTone;
  final List<ShipmentEvent> events;

  const OrderShipment({
    required this.reference,
    required this.courier,
    this.trackingNumber,
    this.statusLabel = '',
    this.statusTone = 'neutral',
    this.events = const [],
  });

  factory OrderShipment.fromJson(Map<String, dynamic> m) {
    final events = _items(m['events']).map(ShipmentEvent.fromJson).toList()
      ..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
    return OrderShipment(
      reference: _text(m['reference']) ?? '',
      courier: _text(m['courier']) ?? '',
      trackingNumber: _text(m['tracking_number']),
      statusLabel: _text(m['status_label']) ?? '',
      statusTone: (_text(m['status_tone']) ?? 'neutral').toLowerCase(),
      events: events,
    );
  }
}

class OrderTotals {
  final Money? subtotal;
  final Money? discount;
  final Money? delivery;
  final Money? tax;
  final Money? total;

  const OrderTotals({this.subtotal, this.discount, this.delivery, this.tax, this.total});

  factory OrderTotals.fromJson(Object? json, {Money? fallbackTotal}) {
    final m = _map(json);
    return OrderTotals(
      subtotal: Money.fromJson(m['subtotal']),
      discount: Money.fromJson(m['discount']),
      delivery: Money.fromJson(m['delivery']),
      tax: Money.fromJson(m['tax']),
      total: Money.fromJson(m['total']) ?? fallbackTotal,
    );
  }

  /// Whether a money row is worth a line (not missing, not zero). This only
  /// reads the server's amount; nothing is calculated.
  static bool shows(Money? money) {
    if (money == null) return false;
    final value = double.tryParse(money.amount);
    return value == null || value != 0;
  }
}

class OrderPayment {
  final String? state;
  final String method;
  final DateTime? expiresAt;
  final DateTime? completedAt;

  const OrderPayment({this.state, this.method = OrderPaymentMethod.cod, this.expiresAt, this.completedAt});

  static OrderPayment? fromJson(Object? json) {
    final m = _map(json);
    if (m.isEmpty) return null;
    return OrderPayment(
      state: _text(m['state'])?.toLowerCase(),
      method: (_text(m['method']) ?? OrderPaymentMethod.cod).toLowerCase(),
      expiresAt: _date(m['expires_at']),
      completedAt: _date(m['completed_at']),
    );
  }
}

/// A moment in the order's life (from `timeline` or `history`).
class OrderEvent {
  final String label;
  final String? status;
  final String? note;
  final String? actor;
  final DateTime? at;

  const OrderEvent({required this.label, this.status, this.note, this.actor, this.at});

  static OrderEvent? fromJson(Map<String, dynamic> m) {
    final status = _text(m['status']) ?? _text(m['new_status']) ?? _text(m['to']) ?? _text(m['event']);
    final label = _text(m['status_label']) ??
        _text(m['new_status_label']) ??
        _text(m['label']) ??
        _text(m['description']) ??
        (status == null ? null : _humanise(status));
    if (label == null) return null;
    return OrderEvent(
      label: label,
      status: status?.toLowerCase(),
      note: _text(m['note']) ?? _text(m['reason']) ?? _text(m['comment']),
      actor: _text(m['actor']) ?? _text(m['by']) ?? _text(m['changed_by']) ?? _text(_map(m['user'])['name']),
      at: _date(m['at'] ?? m['changed_at'] ?? m['created_at'] ?? m['occurred_at']),
    );
  }
}

/// A line that can still go back, with how many may be returned.
class ReturnableLine {
  final String sku;
  final String name;
  final String? variant;
  final int ordered;
  final int max;

  const ReturnableLine({required this.sku, required this.name, this.variant, this.ordered = 0, this.max = 0});

  static ReturnableLine? fromJson(Map<String, dynamic> m) {
    final sku = _text(m['sku']);
    if (sku == null) return null;
    final ordered = _int(m['quantity']) ?? _int(m['ordered']) ?? _int(m['ordered_quantity']) ?? 0;
    final max = _int(m['returnable']) ??
        _int(m['returnable_quantity']) ??
        _int(m['max_quantity']) ??
        _int(m['remaining']) ??
        _int(m['available']) ??
        _int(m['max']) ??
        ordered;
    return ReturnableLine(
      sku: sku,
      name: _text(m['name']) ?? _text(m['product_name']) ?? sku,
      variant: _text(m['variant']),
      ordered: ordered,
      max: max < 0 ? 0 : max,
    );
  }
}

/// Whether a return may be asked for now (`returnable`).
class OrderReturnable {
  final bool eligible;

  /// Why not, when not eligible.
  final String? refusal;
  final DateTime? windowClosesAt;
  final List<ReturnableLine> lines;

  const OrderReturnable({this.eligible = false, this.refusal, this.windowClosesAt, this.lines = const []});

  factory OrderReturnable.fromJson(Object? json) {
    final m = _map(json);
    final refusal = m['refusal'];
    return OrderReturnable(
      eligible: _bool(m['eligible']),
      refusal: refusal is Map
          ? (_text(refusal['message']) ?? _text(refusal['label']) ?? _text(refusal['reason']) ?? _humanise(_text(refusal['code']) ?? ''))
          : _text(refusal),
      windowClosesAt: _date(m['window_closes_at']),
      lines: [
        for (final line in _items(m['lines'])) ?ReturnableLine.fromJson(line),
      ],
    );
  }

  List<ReturnableLine> get returnableLines => lines.where((l) => l.max > 0).toList();
}

/// A return already asked for on this order.
class OrderReturn {
  final String id;
  final String? reference;
  final String status;
  final String statusLabel;
  final String tone;
  final String? reason;
  final String? note;
  final DateTime? requestedAt;
  final Money? refund;

  /// "2 × Name" for each line going back.
  final List<String> lines;
  final bool canCancel;

  const OrderReturn({
    required this.id,
    this.reference,
    this.status = '',
    this.statusLabel = '',
    this.tone = 'neutral',
    this.reason,
    this.note,
    this.requestedAt,
    this.refund,
    this.lines = const [],
    this.canCancel = false,
  });

  factory OrderReturn.fromJson(Map<String, dynamic> m) {
    final status = (_text(m['status']) ?? '').toLowerCase();
    final can = _map(m['can']);
    final lines = <String>[];
    final rawLines = m['lines'] ?? m['items'];
    if (rawLines is Map && rawLines.values.every((v) => v is! Map)) {
      // {"SKU-1": 2}
      rawLines.forEach((sku, qty) {
        final n = _int(qty) ?? 0;
        if (n > 0) lines.add('$n × $sku');
      });
    } else {
      for (final line in _items(rawLines)) {
        final n = _int(line['quantity']) ?? 0;
        final name = _text(line['name']) ?? _text(line['product_name']) ?? _text(line['sku']) ?? '';
        if (name.isNotEmpty) lines.add(n > 0 ? '$n × $name' : name);
      }
    }
    return OrderReturn(
      id: _text(m['id']) ?? '',
      reference: _text(m['reference']) ?? _text(m['number']),
      status: status,
      statusLabel: _text(m['status_label']) ?? _humanise(status),
      tone: (_text(m['status_tone']) ?? _text(m['tone']) ?? '').toLowerCase(),
      reason: _text(m['reason_label']) ?? _text(m['reason']),
      note: _text(m['note']),
      requestedAt: _date(m['requested_at'] ?? m['created_at'] ?? m['opened_at']),
      refund: Money.fromJson(m['refund'] ?? m['refund_amount']),
      lines: lines,
      canCancel: _bool(m['can_cancel']) || _bool(can['cancel']),
    );
  }
}

/// The customer's confirmation of a COD order (by SMS), when the storefront
/// asks for one.
class OrderConfirmation {
  final String label;
  final String tone;
  final DateTime? at;
  final String? detail;

  const OrderConfirmation({required this.label, this.tone = 'neutral', this.at, this.detail});

  static OrderConfirmation? fromJson(Object? json) {
    final m = _map(json);
    if (m.isEmpty) return null;
    final status = _text(m['status']) ?? _text(m['state']);
    final label = _text(m['status_label']) ?? _text(m['label']) ?? (status == null ? null : _humanise(status));
    if (label == null) return null;
    return OrderConfirmation(
      label: label,
      tone: (_text(m['status_tone']) ?? _text(m['tone']) ?? status ?? 'neutral').toLowerCase(),
      at: _date(m['confirmed_at'] ?? m['verified_at'] ?? m['at'] ?? m['sent_at']),
      detail: _text(m['channel_label']) ?? _text(m['mobile']) ?? _text(m['note']),
    );
  }
}

/// `GET /websites/{website}/orders/{order}` (also what a cancellation and a
/// return withdrawal return).
class WebsiteOrderDetail {
  final WebsiteOrderSummary summary;
  final OrderCustomer customer;
  final OrderAddress? shippingAddress;
  final OrderAddress? billingAddress;
  final String? customerNote;
  final DateTime? paidAt;
  final DateTime? cancelledAt;
  final OrderTone? fulfillment;
  final OrderTone? delivery;
  final OrderTone? courier;
  final List<OrderShipment> shipments;
  final OrderTotals totals;
  final List<OrderLine> lines;
  final OrderPayment? payment;

  /// The customer's account (storefront timeline) and the staff history,
  /// together, newest first.
  final List<OrderEvent> activity;
  final OrderConfirmation? confirmation;
  final OrderReturnable returnable;
  final List<OrderReturn> returns;

  /// Return reasons the API accepts.
  final List<String> reasons;
  final bool canCancel;
  final bool canRequestReturn;

  const WebsiteOrderDetail({
    required this.summary,
    this.customer = const OrderCustomer(),
    this.shippingAddress,
    this.billingAddress,
    this.customerNote,
    this.paidAt,
    this.cancelledAt,
    this.fulfillment,
    this.delivery,
    this.courier,
    this.shipments = const [],
    this.totals = const OrderTotals(),
    this.lines = const [],
    this.payment,
    this.activity = const [],
    this.confirmation,
    this.returnable = const OrderReturnable(),
    this.returns = const [],
    this.reasons = ReturnReasons.all,
    this.canCancel = false,
    this.canRequestReturn = false,
  });

  factory WebsiteOrderDetail.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    final summary = WebsiteOrderSummary.fromJson(data);
    final tracks = _map(data['tracks']);
    final can = _map(json['can']);
    final reasons = [
      if (json['reasons'] is List)
        for (final r in json['reasons'] as List)
          ?_text(r is Map ? r['value'] : r),
    ];

    final events = <OrderEvent>[];
    final seen = <String>{};
    for (final raw in [..._items(data['timeline']), ..._items(json['history'])]) {
      final event = OrderEvent.fromJson(raw);
      if (event == null) continue;
      final key = '${event.label}|${event.at?.toIso8601String()}';
      if (seen.add(key)) events.add(event);
    }
    events.sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));

    return WebsiteOrderDetail(
      summary: summary,
      customer: OrderCustomer.fromJson(data['customer_details'], fallbackName: summary.customer),
      shippingAddress: OrderAddress.fromJson(data['shipping_address']),
      billingAddress: OrderAddress.fromJson(data['billing_address']),
      customerNote: _text(data['customer_note']),
      paidAt: _date(data['paid_at']),
      cancelledAt: _date(data['cancelled_at']),
      fulfillment: OrderTone.fromJson(tracks['fulfillment']),
      delivery: OrderTone.fromJson(tracks['delivery']),
      courier: OrderTone.fromJson(tracks['courier']),
      shipments: _items(data['shipments']).map(OrderShipment.fromJson).toList(),
      totals: OrderTotals.fromJson(data['totals'], fallbackTotal: summary.total),
      lines: _items(data['lines']).map(OrderLine.fromJson).toList(),
      payment: OrderPayment.fromJson(data['payment']),
      activity: events,
      confirmation: OrderConfirmation.fromJson(json['confirmation']),
      returnable: OrderReturnable.fromJson(json['returnable']),
      returns: _items(json['returns']).map(OrderReturn.fromJson).toList(),
      reasons: reasons.isEmpty ? ReturnReasons.all : reasons,
      canCancel: _bool(can['cancel']),
      canRequestReturn: _bool(can['request_return']),
    );
  }

  String get id => summary.id;
}

/// The return reasons the API accepts.
abstract final class ReturnReasons {
  static const all = ['damaged', 'wrong_item', 'not_as_described', 'missing_parts', 'changed_mind', 'other'];
}

/// `POST /websites/{website}/orders/{order}/returns`. [idempotencyKey] is
/// made once per attempt and reused on a retry, so a retry is the same
/// request.
class ReturnRequestInput {
  final String reason;

  /// Quantity to return by SKU; lines with 0 are left out.
  final Map<String, int> lines;
  final String note;
  final String idempotencyKey;

  const ReturnRequestInput({
    required this.reason,
    required this.lines,
    this.note = '',
    required this.idempotencyKey,
  });

  Map<String, int> get chosen => {
        for (final entry in lines.entries)
          if (entry.value > 0) entry.key: entry.value,
      };

  bool get isComplete => reason.isNotEmpty && chosen.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'reason': reason,
        'lines': chosen,
        'note': note.trim().isEmpty ? null : note.trim(),
        'idempotency_key': idempotencyKey,
      };
}

String _humanise(String value) {
  final words = value.replaceAll(RegExp(r'[_\-.]+'), ' ').trim();
  if (words.isEmpty) return '';
  return words[0].toUpperCase() + words.substring(1);
}

Map<String, dynamic> _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : const {};

/// A list, or a keyed object of items, as maps.
List<Map<String, dynamic>> _items(Object? value) {
  final raw = value is List ? value : (value is Map ? value.values.toList() : const []);
  return [for (final item in raw) if (item is Map) Map<String, dynamic>.from(item)];
}

String? _text(Object? value) {
  if (value == null || value is Map || value is List) return null;
  final text = value.toString().trim();
  return text.isEmpty || text == 'null' ? null : text;
}

int? _int(Object? value) => value is int ? value : (value is num ? value.toInt() : int.tryParse('${value ?? ''}'));

bool _bool(Object? value) => switch (value) {
      bool b => b,
      num n => n != 0,
      String s => const {'1', 'true', 'yes', 'on'}.contains(s.trim().toLowerCase()),
      _ => false,
    };

DateTime? _date(Object? value) {
  final text = _text(value);
  return text == null ? null : DateTime.tryParse(text);
}
