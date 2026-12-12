/// Orders placed in the dashboard's period and where they stand now, for
/// the "Orders by stage" card.
///
/// `/dashboard` does not send this yet, so today only the sample in
/// `dashboard_demo.dart` fills it.
class DashboardOrderStages {
  /// Orders placed in the period.
  final int placed;

  /// Where those orders stand now, in lifecycle order (pending first).
  final List<DashboardOrderStage> stages;

  const DashboardOrderStages({this.placed = 0, this.stages = const []});

  int countOf(String key) => stages.where((s) => s.key == key).fold(0, (sum, s) => sum + s.count);

  int get delivered => countOf(DashboardOrderStage.delivered);
  int get returned => countOf(DashboardOrderStage.returned);
  int get cancelled => countOf(DashboardOrderStage.cancelled);

  /// Deliveries that reached an end: delivered or returned.
  int get finished => delivered + returned;

  /// Delivered of finished deliveries, 0–1; null when none finished.
  double? get deliveryRate => finished == 0 ? null : delivered / finished;

  /// Cancelled of orders placed, 0–1; null when none were placed.
  double? get cancelRate => placed == 0 ? null : cancelled / placed;

  /// Returned of finished deliveries, 0–1; null when none finished.
  double? get returnRate => finished == 0 ? null : returned / finished;
}

/// One stage ("Delivered", 26 orders).
class DashboardOrderStage {
  static const pending = 'pending';
  static const processing = 'processing';
  static const shipped = 'shipped';
  static const delivered = 'delivered';
  static const returned = 'returned';
  static const cancelled = 'cancelled';

  final String key;

  /// Translation key of the stage's name.
  final String label;
  final int count;

  const DashboardOrderStage({required this.key, required this.label, this.count = 0});
}

/// 0.929 → "92.9%"; null (nothing to divide by) stays null.
String? percentText(double? rate) => rate == null ? null : '${(rate * 100).toStringAsFixed(1)}%';
