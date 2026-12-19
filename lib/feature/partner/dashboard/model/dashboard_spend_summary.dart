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
    final points = spend.series.isEmpty ? const <SpendPointModel>[] : spend.series.first.points;
    return DashboardSpendSummary(
      totalFormatted: spend.total?.text ?? '',
      total: spend.total?.value ?? 0,
      months: spend.months,
      points: [for (final p in points) DashboardSpendItem.of(p.label, p.amount)],
      slices: [for (final b in spend.breakdown) DashboardSpendItem.of(b.label, b.amount)],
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

  /// A month or purpose as `/dashboard` sends it.
  factory DashboardSpendItem.of(String? label, DashboardMoneyModel? amount) =>
      DashboardSpendItem(label: label ?? '', value: amount?.value ?? 0, formatted: amount?.text ?? '');
}

/// 8100 → "৳8,100.00", for figures the app works out itself.
String formatTaka(double value) => '৳${NumberFormat('#,##0.00', 'en_US').format(value)}';
