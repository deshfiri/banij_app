import 'dart:convert';

class DashboardModel {
  final DashboardDataModel? data;
  final bool? success;
  final String? message;

  DashboardModel({
    this.data,
    this.success,
    this.message,
  });

  factory DashboardModel.fromRawJson(String str) =>
      DashboardModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DashboardModel.fromJson(dynamic jsonInput) {
    if (jsonInput is Map<String, dynamic>) {
      return DashboardModel(
        data: jsonInput["data"] != null && jsonInput["data"] is Map<String, dynamic>
            ? DashboardDataModel.fromJson(jsonInput["data"])
            : null,
        success: jsonInput["success"] is bool ? jsonInput["success"] : true,
        message: jsonInput["message"] as String?,
      );
    }
    return DashboardModel(success: true);
  }

  Map<String, dynamic> toJson() => {
        "data": data?.toJson(),
        if (success != null) "success": success,
        if (message != null) "message": message,
      };
}

/// `GET /dashboard`'s `data`.
class DashboardDataModel {
  final GreetingModel? greeting;
  final StandingModel? standing;
  final WalletUsableModel? walletUsable;
  final SpendModel? spend;

  /// The period the figures cover.
  final DashboardFiltersModel? filters;

  /// Sales, orders and profit for the period, and where the orders stand.
  final DashboardOverviewModel? overview;

  DashboardDataModel({
    this.greeting,
    this.standing,
    this.walletUsable,
    this.spend,
    this.filters,
    this.overview,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) => DashboardDataModel(
        greeting: _map(json["greeting"], GreetingModel.fromJson),
        standing: _map(json["standing"], StandingModel.fromJson),
        walletUsable: _map(json["wallet_usable"], WalletUsableModel.fromJson),
        spend: _map(json["spend"], SpendModel.fromJson),
        filters: _map(json["filters"], DashboardFiltersModel.fromJson),
        overview: _map(json["overview"], DashboardOverviewModel.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "greeting": greeting?.toJson(),
        "standing": standing?.toJson(),
        "wallet_usable": walletUsable?.toJson(),
        "spend": spend?.toJson(),
        "filters": filters?.toJson(),
        "overview": overview?.toJson(),
      };
}

class GreetingModel {
  final String? name;
  final String? period;

  GreetingModel({this.name, this.period});

  factory GreetingModel.fromJson(Map<String, dynamic> json) => GreetingModel(
        name: json["name"] as String?,
        period: json["period"] as String?,
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "period": period,
      };
}

class StandingModel {
  final String? status;
  final String? label;
  final String? tone;
  final bool? needsAttention;
  final ActionModel? action;

  StandingModel({
    this.status,
    this.label,
    this.tone,
    this.needsAttention,
    this.action,
  });

  factory StandingModel.fromJson(Map<String, dynamic> json) => StandingModel(
        status: json["status"] as String?,
        label: json["label"] as String?,
        tone: json["tone"] as String?,
        needsAttention: json["needs_attention"] is bool ? json["needs_attention"] : null,
        action: json["action"] != null && json["action"] is Map<String, dynamic>
            ? ActionModel.fromJson(json["action"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "label": label,
        "tone": tone,
        "needs_attention": needsAttention,
        "action": action?.toJson(),
      };
}

class ActionModel {
  final String? label;
  final String? screen;

  ActionModel({this.label, this.screen});

  factory ActionModel.fromJson(Map<String, dynamic> json) => ActionModel(
        label: json["label"] as String?,
        screen: json["screen"] as String?,
      );

  Map<String, dynamic> toJson() => {
        "label": label,
        "screen": screen,
      };
}

/// The wallet balance that can be spent: `{amount, currency, formatted}`.
typedef WalletUsableModel = DashboardMoneyModel;

/// A money value: `{"amount": "9154.00", "currency": "BDT", "formatted":
/// "৳9,154.00"}`.
class DashboardMoneyModel {
  final String? amount;
  final String? currency;
  final String? formatted;

  DashboardMoneyModel({this.amount, this.currency, this.formatted});

  factory DashboardMoneyModel.fromJson(Map<String, dynamic> json) => DashboardMoneyModel(
        amount: json["amount"]?.toString(),
        currency: json["currency"] as String?,
        formatted: json["formatted"]?.toString(),
      );

  /// Reads `{amount, formatted}`, a bare number or a bare text; null when
  /// nothing was sent.
  static DashboardMoneyModel? fromAny(Object? raw) {
    if (raw is Map) return DashboardMoneyModel.fromJson(Map<String, dynamic>.from(raw));
    if (raw == null) return null;
    final text = raw.toString().trim();
    if (text.isEmpty) return null;
    if (raw is num) return DashboardMoneyModel(amount: text);
    return DashboardMoneyModel(formatted: text.startsWith('৳') ? text : '৳$text');
  }

  /// The amount as a number ("9154.00" → 9154), read from [formatted]
  /// when no amount was sent.
  double get value =>
      double.tryParse(amount?.trim() ?? '') ??
      double.tryParse((formatted ?? '').replaceAll(RegExp(r'[^0-9.]'), '')) ??
      0;

  /// The server's text, else the amount with a Taka sign; empty when
  /// nothing was sent.
  String get text {
    final shown = formatted?.trim() ?? '';
    if (shown.isNotEmpty) return shown;
    final raw = amount?.trim() ?? '';
    return raw.isEmpty ? '' : '৳$raw';
  }

  Map<String, dynamic> toJson() => {
        "amount": amount,
        "currency": currency,
        "formatted": formatted,
      };
}

/// What was paid: the total, a monthly series and a breakdown by purpose.
class SpendModel {
  final DashboardMoneyModel? total;

  /// How many months the series covers.
  final int? months;
  final List<SpendSeriesModel> series;
  final List<SpendBreakdownModel> breakdown;

  SpendModel({this.total, this.months, this.series = const [], this.breakdown = const []});

  factory SpendModel.fromJson(Map<String, dynamic> json) => SpendModel(
        total: DashboardMoneyModel.fromAny(json["total"]),
        months: _intOrNull(json["months"]),
        series: _list(json["series"], SpendSeriesModel.fromJson),
        breakdown: _list(json["breakdown"], SpendBreakdownModel.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "total": total?.toJson(),
        "months": months,
        "series": [for (final s in series) s.toJson()],
        "breakdown": [for (final b in breakdown) b.toJson()],
      };
}

/// One line of the spend chart (`{"key": "spend", "label": "Paid",
/// "points": [...]}`).
class SpendSeriesModel {
  final String? key;
  final String? label;
  final List<SpendPointModel> points;

  SpendSeriesModel({this.key, this.label, this.points = const []});

  factory SpendSeriesModel.fromJson(Map<String, dynamic> json) => SpendSeriesModel(
        key: json["key"]?.toString(),
        label: json["label"]?.toString(),
        points: _list(json["points"], SpendPointModel.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "key": key,
        "label": label,
        "points": [for (final p in points) p.toJson()],
      };
}

/// One month of a series: `{"label": "Dec", "formatted": "৳0.00"}`, with
/// an optional `amount` (a number or `{amount, formatted}`).
class SpendPointModel {
  final String? label;
  final DashboardMoneyModel? amount;

  SpendPointModel({this.label, this.amount});

  factory SpendPointModel.fromJson(Map<String, dynamic> json) => SpendPointModel(
        label: json["label"]?.toString(),
        amount: _moneyIn(json),
      );

  Map<String, dynamic> toJson() => {
        "label": label,
        "amount": amount?.amount,
        "formatted": amount?.formatted,
      };
}

/// One purpose in the breakdown (`{"label": "Wholesale", "amount": ...,
/// "formatted": ...}`).
class SpendBreakdownModel {
  final String? key;
  final String? label;
  final DashboardMoneyModel? amount;

  SpendBreakdownModel({this.key, this.label, this.amount});

  factory SpendBreakdownModel.fromJson(Map<String, dynamic> json) => SpendBreakdownModel(
        key: json["key"]?.toString(),
        label: json["label"]?.toString(),
        amount: _moneyIn(json),
      );

  Map<String, dynamic> toJson() => {
        if (key != null) "key": key,
        "label": label,
        "amount": amount?.amount,
        "formatted": amount?.formatted,
      };
}

/// The period the dashboard's figures cover.
class DashboardFiltersModel {
  /// "all_time", or the period picked.
  final String? period;

  /// Dates as "2026-12-13"; [from] is null for all time.
  final String? from;
  final String? to;

  /// The period compared against; null when nothing is compared.
  final String? previousFrom;
  final String? previousTo;

  /// The website the figures are limited to; null for all of them.
  final Object? website;

  DashboardFiltersModel({this.period, this.from, this.to, this.previousFrom, this.previousTo, this.website});

  factory DashboardFiltersModel.fromJson(Map<String, dynamic> json) => DashboardFiltersModel(
        period: json["period"]?.toString(),
        from: json["from"]?.toString(),
        to: json["to"]?.toString(),
        previousFrom: json["previous_from"]?.toString(),
        previousTo: json["previous_to"]?.toString(),
        website: json["website"],
      );

  Map<String, dynamic> toJson() => {
        "period": period,
        "from": from,
        "to": to,
        "previous_from": previousFrom,
        "previous_to": previousTo,
        "website": website,
      };
}

/// The period's headline figures and where its orders stand.
class DashboardOverviewModel {
  /// Value of the orders placed (money).
  final DashboardMetricModel? salesPlaced;

  /// How many orders were placed (count).
  final DashboardMetricModel? ordersPlaced;

  /// Profit paid out to the partner (money).
  final DashboardMetricModel? profitReleased;
  final DashboardStagesModel? stages;

  DashboardOverviewModel({this.salesPlaced, this.ordersPlaced, this.profitReleased, this.stages});

  factory DashboardOverviewModel.fromJson(Map<String, dynamic> json) => DashboardOverviewModel(
        salesPlaced: _map(json["sales_placed"], DashboardMetricModel.fromJson),
        ordersPlaced: _map(json["orders_placed"], DashboardMetricModel.fromJson),
        profitReleased: _map(json["profit_released"], DashboardMetricModel.fromJson),
        stages: _map(json["stages"], DashboardStagesModel.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "sales_placed": salesPlaced?.toJson(),
        "orders_placed": ordersPlaced?.toJson(),
        "profit_released": profitReleased?.toJson(),
        "stages": stages?.toJson(),
      };
}

/// One headline figure: `{"kind": "money" | "count", "value": ...,
/// "formatted": "৳9,154.00", "previous": ..., "change": ..., "available":
/// true}`. A money `value` is `{amount, currency, formatted}`; a count is a
/// number.
class DashboardMetricModel {
  static const money = 'money';
  static const count = 'count';

  final String? kind;

  /// The figure as a number: the amount for money, the count for counts.
  final double? value;

  /// The money value as sent; null for counts.
  final DashboardMoneyModel? moneyValue;
  final String? formatted;

  /// The same figure for the period compared against; null when nothing
  /// is compared.
  final double? previous;

  /// The change from [previous], kept as sent (null while nothing is
  /// compared).
  final Object? change;

  /// False when the figure can't be worked out for the period.
  final bool available;

  DashboardMetricModel({
    this.kind,
    this.value,
    this.moneyValue,
    this.formatted,
    this.previous,
    this.change,
    this.available = true,
  });

  factory DashboardMetricModel.fromJson(Map<String, dynamic> json) {
    final raw = json["value"];
    final money = raw is Map ? DashboardMoneyModel.fromAny(raw) : null;
    final previous = json["previous"];
    return DashboardMetricModel(
      kind: json["kind"]?.toString(),
      value: money?.value ?? _doubleOrNull(raw),
      moneyValue: money,
      formatted: json["formatted"]?.toString() ?? money?.formatted,
      previous: previous is Map ? DashboardMoneyModel.fromAny(previous)?.value : _doubleOrNull(previous),
      change: json["change"],
      available: json["available"] is bool ? json["available"] : true,
    );
  }

  /// The figure as the server formats it, else worked out from [value].
  String get text {
    final shown = formatted?.trim() ?? '';
    if (shown.isNotEmpty) return shown;
    if (moneyValue != null) return moneyValue!.text;
    final number = value;
    if (number == null) return '';
    return number == number.roundToDouble() ? '${number.toInt()}' : '$number';
  }

  Map<String, dynamic> toJson() => {
        "kind": kind,
        "value": moneyValue?.toJson() ?? (value != null && value == value!.roundToDouble() ? value!.toInt() : value),
        "formatted": formatted,
        "previous": previous,
        "change": change,
        "available": available,
      };
}

/// Where the period's orders stand now: a slice per stage for the donut,
/// the orders still being handled and the delivery, cancellation and
/// return rates.
class DashboardStagesModel {
  final List<DashboardStageSliceModel> slices;

  /// Orders placed in the period.
  final int total;

  /// Orders not yet processed.
  final int awaitingProcessing;

  /// Orders out for delivery.
  final int inDelivery;
  final DashboardRateModel? deliverySuccess;
  final DashboardRateModel? cancellation;

  /// Sent as `return`.
  final DashboardRateModel? returns;

  DashboardStagesModel({
    this.slices = const [],
    this.total = 0,
    this.awaitingProcessing = 0,
    this.inDelivery = 0,
    this.deliverySuccess,
    this.cancellation,
    this.returns,
  });

  factory DashboardStagesModel.fromJson(Map<String, dynamic> json) => DashboardStagesModel(
        slices: _list(json["slices"], DashboardStageSliceModel.fromJson),
        total: _intOrNull(json["total"]) ?? 0,
        awaitingProcessing: _intOrNull(json["awaiting_processing"]) ?? 0,
        inDelivery: _intOrNull(json["in_delivery"]) ?? 0,
        deliverySuccess: _map(json["delivery_success"], DashboardRateModel.fromJson),
        cancellation: _map(json["cancellation"], DashboardRateModel.fromJson),
        returns: _map(json["return"], DashboardRateModel.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "slices": [for (final s in slices) s.toJson()],
        "total": total,
        "awaiting_processing": awaitingProcessing,
        "in_delivery": inDelivery,
        "delivery_success": deliverySuccess?.toJson(),
        "cancellation": cancellation?.toJson(),
        "return": returns?.toJson(),
      };
}

/// One stage in the donut: `{"key": "cancelled", "label": "Cancelled",
/// "value": 6, "formatted": "6"}`.
class DashboardStageSliceModel {
  final String? key;
  final String? label;
  final int value;
  final String? formatted;

  DashboardStageSliceModel({this.key, this.label, this.value = 0, this.formatted});

  factory DashboardStageSliceModel.fromJson(Map<String, dynamic> json) => DashboardStageSliceModel(
        key: json["key"]?.toString(),
        label: json["label"]?.toString(),
        value: _intOrNull(json["value"]) ?? 0,
        formatted: json["formatted"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "key": key,
        "label": label,
        "value": value,
        "formatted": formatted,
      };
}

/// A rate: `{"kind": "rate", "value": "100.0", "formatted": "100.0%",
/// "numerator": 6, "denominator": 6, "available": true}`. [value] is a
/// percentage; it is null ("N/A") when there is nothing to divide by.
class DashboardRateModel {
  final String? kind;

  /// Percent, 0–100.
  final double? value;
  final String? formatted;
  final int numerator;
  final int denominator;
  final bool available;

  DashboardRateModel({
    this.kind,
    this.value,
    this.formatted,
    this.numerator = 0,
    this.denominator = 0,
    this.available = false,
  });

  factory DashboardRateModel.fromJson(Map<String, dynamic> json) => DashboardRateModel(
        kind: json["kind"]?.toString(),
        value: _doubleOrNull(json["value"]),
        formatted: json["formatted"]?.toString(),
        numerator: _intOrNull(json["numerator"]) ?? 0,
        denominator: _intOrNull(json["denominator"]) ?? 0,
        available: json["available"] is bool ? json["available"] : json["value"] != null,
      );

  /// The rate as a share, 0–1; null when it isn't available.
  double? get fraction {
    if (!available) return null;
    final percent = value;
    if (percent != null) return (percent / 100).clamp(0.0, 1.0);
    return denominator > 0 ? numerator / denominator : null;
  }

  Map<String, dynamic> toJson() => {
        "kind": kind,
        "value": value?.toStringAsFixed(1),
        "formatted": formatted,
        "numerator": numerator,
        "denominator": denominator,
        "available": available,
      };
}

/// [raw] read with [fromJson] when it is an object; otherwise null.
T? _map<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) =>
    raw is Map ? fromJson(Map<String, dynamic>.from(raw)) : null;

/// The objects in [raw] read with [fromJson]; empty when it isn't a list.
List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) =>
    raw is List ? [for (final item in raw.whereType<Map>()) fromJson(Map<String, dynamic>.from(item))] : <T>[];

/// The money in an item that sends `amount` as an object, or `amount` and
/// `formatted` side by side.
DashboardMoneyModel? _moneyIn(Map<String, dynamic> json) {
  final amount = json["amount"];
  if (amount is Map) return DashboardMoneyModel.fromAny(amount);
  if (amount == null && json["formatted"] == null) return null;
  return DashboardMoneyModel(amount: amount?.toString(), formatted: json["formatted"]?.toString());
}

/// 6, 6.0 or "6" → 6.
int? _intOrNull(Object? raw) => raw is num ? raw.toInt() : int.tryParse(raw?.toString().trim() ?? '');

/// 100, "100.0" → 100.0.
double? _doubleOrNull(Object? raw) => raw is num ? raw.toDouble() : double.tryParse(raw?.toString().trim() ?? '');
