import 'dart:convert';

/// Answer of `POST /wallet/top-up`: the gateway page to open. The wallet is
/// credited only when the gateway's settlement lands, never by this call.
class WalletTopUpModel {
  final String? message;
  final String? redirectUrl;

  /// The recorded payment (`payment`).
  final Map<String, dynamic>? payment;

  /// What the money will do (`plan`: deposit to close, spendable part).
  final Map<String, dynamic>? plan;
  final dynamic data;

  WalletTopUpModel({this.message, this.redirectUrl, this.payment, this.plan, this.data});

  factory WalletTopUpModel.fromRawJson(String str) => WalletTopUpModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory WalletTopUpModel.fromJson(Map<String, dynamic> json) {
    final data = json["data"] is Map ? Map<String, dynamic>.from(json["data"] as Map) : null;
    Map<String, dynamic>? map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;
    return WalletTopUpModel(
      message: json["message"]?.toString(),
      redirectUrl: (json["redirect_url"] ?? data?["redirect_url"] ?? json["url"])?.toString(),
      payment: map(json["payment"] ?? data?["payment"]),
      plan: map(json["plan"] ?? data?["plan"]),
      data: json["data"],
    );
  }

  Map<String, dynamic> toJson() => {
        "message": message,
        "redirect_url": redirectUrl,
        "payment": payment,
        "plan": plan,
        "data": data,
      };

  /// [redirectUrl] is a web page that can be opened in the payment view.
  bool get hasGatewayPage {
    final uri = Uri.tryParse(redirectUrl ?? '');
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
  }
}

/// Money as the API sends it: `{amount: "500.00", currency, formatted}`.
class TopUpMoney {
  final double amount;
  final String formatted;

  const TopUpMoney({this.amount = 0, this.formatted = ''});

  static TopUpMoney? fromJson(Object? json) {
    if (json is! Map) return null;
    final raw = json['amount'];
    final amount = raw is num ? raw.toDouble() : double.tryParse(raw?.toString() ?? '') ?? 0;
    return TopUpMoney(amount: amount, formatted: json['formatted']?.toString() ?? '');
  }

  /// The server's text, or "৳500.00".
  String get display => formatted.isNotEmpty ? formatted : '৳${amount.toStringAsFixed(2)}';
}

/// A gateway that can take Taka, from `GET /wallet/top-up`.
class TopUpGateway {
  /// Sent as `gateway` to `POST /wallet/top-up`.
  final String value;
  final String label;

  /// Shown when the gateway converts currency; null otherwise.
  final String? conversionNotice;

  const TopUpGateway({required this.value, required this.label, this.conversionNotice});

  factory TopUpGateway.fromJson(Map json) {
    final notice = json['conversion_notice'];
    String? noticeText;
    if (notice is String && notice.trim().isNotEmpty) {
      noticeText = notice.trim();
    } else if (notice is Map) {
      noticeText = (notice['message'] ?? notice['text'] ?? notice['label'] ?? notice['notice'])?.toString();
    }
    final value = json['value']?.toString() ?? '';
    return TopUpGateway(
      value: value,
      label: json['label']?.toString() ?? value,
      conversionNotice: noticeText == null || noticeText.isEmpty ? null : noticeText,
    );
  }
}

/// `GET /wallet/top-up`: the least that may be paid in now, a suggested
/// amount, and the gateways. Every figure is worked out on the server.
class WalletTopUpOptions {
  final TopUpMoney? minimum;
  final TopUpMoney? suggested;
  final List<TopUpGateway> gateways;

  const WalletTopUpOptions({this.minimum, this.suggested, this.gateways = const []});

  factory WalletTopUpOptions.fromJson(Map<String, dynamic> json) {
    final body = json['data'] is Map && !json.containsKey('gateways') ? json['data'] as Map : json;
    final gateways = body['gateways'];
    return WalletTopUpOptions(
      minimum: TopUpMoney.fromJson(body['minimum']),
      suggested: TopUpMoney.fromJson(body['suggested']),
      gateways: gateways is List
          ? gateways.whereType<Map>().map(TopUpGateway.fromJson).where((g) => g.value.isNotEmpty).toList()
          : const [],
    );
  }

  /// Why [amountText] cannot be sent, or null when it can: positive, at
  /// most two decimals and not below [minimum] (the server checks again).
  String? amountProblem(String amountText) {
    final text = amountText.trim();
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) return 'Enter an amount like 500 or 500.50';
    final amount = double.parse(text);
    if (amount <= 0) return 'Enter an amount above zero';
    final min = minimum;
    if (min != null && amount < min.amount) return 'The minimum top-up is ${min.display}';
    return null;
  }
}
