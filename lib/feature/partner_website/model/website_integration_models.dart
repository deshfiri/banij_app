/// Storefront connection (step 8 of the partner websites guide):
/// `GET /websites/{website}/integration`. Read-only: platform staff issue
/// credentials and set up the webhook; the app can only retry a failed
/// delivery and push a sync.
///
/// The API documents the lists (`credentials`, `recent_calls`,
/// `deliveries`, `failures`) loosely, so each item is read from the likely
/// keys and anything missing is simply not shown.
library;

/// An API credential the storefront uses. Only the key id and a hint; a
/// secret is never returned.
class IntegrationCredential {
  final String? name;
  final String? keyId;
  final String? hint;
  final String status;
  final String? statusLabel;
  final DateTime? lastUsedAt;
  final DateTime? issuedAt;
  final DateTime? expiresAt;

  const IntegrationCredential({
    this.name,
    this.keyId,
    this.hint,
    this.status = '',
    this.statusLabel,
    this.lastUsedAt,
    this.issuedAt,
    this.expiresAt,
  });

  factory IntegrationCredential.fromJson(Map<String, dynamic> m) {
    final revoked = _date(m['revoked_at']) != null;
    final status = (_text(m['status']) ??
            (revoked ? 'revoked' : (m.containsKey('is_active') ? (_bool(m['is_active']) ? 'active' : 'inactive') : '')))
        .toLowerCase();
    return IntegrationCredential(
      name: _text(m['name']) ?? _text(m['label']),
      keyId: _text(m['key_id']) ?? _text(m['key']) ?? _text(m['client_id']) ?? _text(m['id']),
      hint: _text(m['hint']) ?? _text(m['secret_hint']) ?? _text(m['key_hint']),
      status: status,
      statusLabel: _text(m['status_label']),
      lastUsedAt: _date(m['last_used_at']),
      issuedAt: _date(m['issued_at'] ?? m['created_at']),
      expiresAt: _date(m['expires_at']),
    );
  }

  bool get isActive => status.isEmpty || status == 'active';
}

/// Where the ERP tells the storefront that products, prices or stock
/// changed; null until staff set one up.
class IntegrationWebhook {
  final String url;
  final String? secretHint;
  final bool isActive;
  final DateTime? rotatedAt;
  final DateTime? previousSecretExpiresAt;

  const IntegrationWebhook({
    required this.url,
    this.secretHint,
    this.isActive = true,
    this.rotatedAt,
    this.previousSecretExpiresAt,
  });

  static IntegrationWebhook? fromJson(Object? json) {
    final m = _map(json);
    final url = _text(m['url']);
    if (url == null) return null;
    return IntegrationWebhook(
      url: url,
      secretHint: _text(m['secret_hint']),
      isActive: m.containsKey('is_active') ? _bool(m['is_active']) : true,
      rotatedAt: _date(m['rotated_at']),
      previousSecretExpiresAt: _date(m['previous_secret_expires_at']),
    );
  }
}

/// One webhook delivery (or one that gave up and waits for a retry).
class IntegrationDelivery {
  /// What the retry path uses (`{delivery}` is its `event_id`).
  final String eventId;
  final String event;
  final String status;
  final String? statusLabel;
  final int? attempts;
  final int? responseCode;
  final String? error;
  final DateTime? at;
  final DateTime? nextAttemptAt;

  const IntegrationDelivery({
    required this.eventId,
    this.event = '',
    this.status = '',
    this.statusLabel,
    this.attempts,
    this.responseCode,
    this.error,
    this.at,
    this.nextAttemptAt,
  });

  factory IntegrationDelivery.fromJson(Map<String, dynamic> m) => IntegrationDelivery(
        eventId: _text(m['event_id']) ?? _text(m['id']) ?? '',
        event: _text(m['event_label']) ?? _text(m['event']) ?? _text(m['event_type']) ?? _text(m['type']) ?? '',
        status: (_text(m['status']) ?? _text(m['state']) ?? '').toLowerCase(),
        statusLabel: _text(m['status_label']),
        attempts: _int(m['attempts'] ?? m['attempt_count']),
        responseCode: _int(m['response_code'] ?? m['response_status'] ?? m['http_status'] ?? m['status_code']),
        error: _text(m['error']) ?? _text(m['last_error']) ?? _text(m['failure_reason']),
        at: _date(m['delivered_at'] ?? m['failed_at'] ?? m['last_attempt_at'] ?? m['sent_at'] ?? m['created_at']),
        nextAttemptAt: _date(m['next_attempt_at']),
      );

  /// "product.updated" → "Product updated".
  String get eventLabel => _humanise(event.isEmpty ? 'Event' : event);
}

/// One call the storefront made, as it was answered (already redacted).
class IntegrationCall {
  final String method;
  final String path;
  final int? statusCode;
  final String? requestId;
  final int? durationMs;
  final DateTime? at;

  const IntegrationCall({
    this.method = '',
    this.path = '',
    this.statusCode,
    this.requestId,
    this.durationMs,
    this.at,
  });

  factory IntegrationCall.fromJson(Map<String, dynamic> m) => IntegrationCall(
        method: (_text(m['method']) ?? '').toUpperCase(),
        path: _text(m['path']) ?? _text(m['endpoint']) ?? _text(m['route']) ?? _text(m['url']) ?? '',
        statusCode: _int(m['status'] ?? m['status_code'] ?? m['response_status']),
        requestId: _text(m['request_id']) ?? _text(m['id']),
        durationMs: _int(m['duration_ms'] ?? m['duration']),
        at: _date(m['at'] ?? m['created_at'] ?? m['called_at']),
      );
}

/// The whole integration resource.
class WebsiteIntegration {
  /// The base address the storefront calls.
  final String? apiBase;
  final List<IntegrationCredential> credentials;
  final IntegrationWebhook? webhook;
  final List<IntegrationCall> recentCalls;
  final List<IntegrationDelivery> deliveries;
  final List<IntegrationDelivery> failures;

  const WebsiteIntegration({
    this.apiBase,
    this.credentials = const [],
    this.webhook,
    this.recentCalls = const [],
    this.deliveries = const [],
    this.failures = const [],
  });

  factory WebsiteIntegration.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    final credentials = data['credentials'] is Map && _map(data['credentials']).containsKey('key_id')
        ? [_map(data['credentials'])] // a single credential object
        : _items(data['credentials']);
    return WebsiteIntegration(
      apiBase: _text(data['api_base']),
      credentials: credentials.map(IntegrationCredential.fromJson).toList(),
      webhook: IntegrationWebhook.fromJson(data['webhook']),
      recentCalls: _items(data['recent_calls']).map(IntegrationCall.fromJson).toList(),
      deliveries: _items(data['deliveries']).map(IntegrationDelivery.fromJson).toList(),
      failures: _items(data['failures']).map(IntegrationDelivery.fromJson).where((d) => d.eventId.isNotEmpty).toList(),
    );
  }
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
