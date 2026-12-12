import 'package:intl/intl.dart';

import 'dashboard_model.dart';

/// The dashboard's `spend` read for display: the total paid, the monthly
/// points of the first series and the breakdown by purpose. Every amount
/// shown is the server's text; the numbers only size the bars and shares.
class DashboardSpendSummary {
  /// The total as the server formats it ("৳48,600.00"); empty when unknown.
  final String totalFormatted;
  final double total;

  /// How many months the series covers; null when not sent.
  final int? months;
  final List<DashboardSpendItem> points;

  /// Largest first, as the server sends them.
  final List<DashboardSpendItem> slices;

  const DashboardSpendSummary({
    this.totalFormatted = '',
    this.total = 0,
    this.months,
    this.points = const [],
    this.slices = const [],
  });

  factory DashboardSpendSummary.from(SpendModel? spend) {
    if (spend == null) return const DashboardSpendSummary();
    final series = spend.series ?? const [];
    final first = series.isNotEmpty && series.first is Map ? series.first as Map : const {};
    final rawPoints = first['points'] is List ? first['points'] as List : const [];
    final (total, totalFormatted) = _amount(spend.total);
    return DashboardSpendSummary(
      totalFormatted: totalFormatted,
      total: total,
      months: int.tryParse(spend.months ?? ''),
      points: [for (final p in rawPoints.whereType<Map>()) DashboardSpendItem.fromJson(p)],
      slices: [for (final s in (spend.breakdown ?? const []).whereType<Map>()) DashboardSpendItem.fromJson(s)],
    );
  }

  /// Anything was paid in the period.
  bool get hasSpend => total > 0 || points.any((p) => p.value > 0) || slices.any((s) => s.value > 0);

  /// The highest month, for the chart's scale.
  double get peak => points.fold(0, (max, p) => p.value > max ? p.value : max);

  /// The latest month, or null without a series.
  DashboardSpendItem? get latest => points.isEmpty ? null : points.last;

  /// The month with the most paid (the earliest on a tie), or null without
  /// a series.
  DashboardSpendItem? get peakMonth => points.isEmpty ? null : points.reduce((top, p) => p.value > top.value ? p : top);

  /// Paid per month on average across the series ("৳8,100.00").
  String get averageFormatted =>
      formatTaka(points.isEmpty ? 0 : points.fold<double>(0, (sum, p) => sum + p.value) / points.length);

  double get _slicesTotal => slices.fold(0, (sum, s) => sum + s.value);

  /// [slice]'s part of the breakdown, 0–1.
  double shareOf(DashboardSpendItem slice) => _slicesTotal <= 0 ? 0 : slice.value / _slicesTotal;
}

/// One month of the series ("Nov", ৳12,600.00) or one purpose in the
/// breakdown ("Wholesale orders", ৳30,200.00).
class DashboardSpendItem {
  final String label;
  final double value;

  /// The server's text, else the amount with a Taka sign; empty when
  /// nothing was sent.
  final String formatted;

  const DashboardSpendItem({required this.label, this.value = 0, this.formatted = ''});

  /// Reads `{label, amount, formatted}` or `{label, amount: {amount,
  /// formatted}}`.
  factory DashboardSpendItem.fromJson(Map json) {
    final (value, formatted) = _amount(json['amount'] is Map ? json['amount'] : json);
    return DashboardSpendItem(label: json['label']?.toString() ?? '', value: value, formatted: formatted);
  }
}

/// A money value sent as `{amount, formatted}`, a number or text: its
/// number and its text.
(double, String) _amount(Object? raw) {
  if (raw is Map) {
    final amount = raw['amount']?.toString().trim() ?? '';
    final formatted = raw['formatted']?.toString().trim() ?? '';
    final value = double.tryParse(amount) ?? _number(formatted);
    return (value, formatted.isNotEmpty ? formatted : (amount.isEmpty ? '' : '৳$amount'));
  }
  if (raw is num) return (raw.toDouble(), '৳$raw');
  final text = raw?.toString().trim() ?? '';
  if (text.isEmpty) return (0, '');
  return (_number(text), text.startsWith('৳') ? text : '৳$text');
}

/// "৳12,600.00" → 12600.
double _number(String text) => double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

/// 8100 → "৳8,100.00", for figures the app works out itself.
String formatTaka(double value) => '৳${NumberFormat('#,##0.00', 'en_US').format(value)}';
