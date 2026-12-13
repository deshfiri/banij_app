import 'dashboard_model.dart';

/// Orders placed in the dashboard's period and where they stand now, for
/// the "Orders by stage" card and the home card's orders row.
///
/// Read from `/dashboard`'s `overview.stages` with [DashboardOrderStages.from];
/// the rates are the server's own.
class DashboardOrderStages {
  /// Orders placed in the period.
  final int placed;

  /// Where those orders stand now, as the server orders the slices.
  final List<DashboardOrderStage> stages;

  /// Orders not yet processed.
  final int awaitingProcessing;

  /// Orders out for delivery.
  final int inDelivery;

  /// Delivered of finished deliveries.
  final DashboardOrderRate delivery;

  /// Cancelled of orders placed.
  final DashboardOrderRate cancellation;

  /// Returned of finished deliveries.
  final DashboardOrderRate returns;

  const DashboardOrderStages({
    this.placed = 0,
    this.stages = const [],
    this.awaitingProcessing = 0,
    this.inDelivery = 0,
    this.delivery = const DashboardOrderRate(),
    this.cancellation = const DashboardOrderRate(),
    this.returns = const DashboardOrderRate(),
  });

  /// Rates and counts worked out from the stages alone (the sample data).
  factory DashboardOrderStages.fromStages({required int placed, required List<DashboardOrderStage> stages}) {
    int count(String key) => stages.where((s) => s.key == key).fold(0, (sum, s) => sum + s.count);
    final delivered = count(DashboardOrderStage.delivered);
    final returned = count(DashboardOrderStage.returned);
    return DashboardOrderStages(
      placed: placed,
      stages: stages,
      awaitingProcessing: count(DashboardOrderStage.pending) + count(DashboardOrderStage.processing),
      inDelivery: count(DashboardOrderStage.shipped),
      delivery: DashboardOrderRate.of(delivered, delivered + returned),
      cancellation: DashboardOrderRate.of(count(DashboardOrderStage.cancelled), placed),
      returns: DashboardOrderRate.of(returned, delivered + returned),
    );
  }

  /// `/dashboard`'s stages; null when it sent none.
  static DashboardOrderStages? from(DashboardStagesModel? model) {
    if (model == null) return null;
    final stages = [
      for (final slice in model.slices)
        DashboardOrderStage(
          key: slice.key ?? '',
          label: DashboardOrderStage.labelKeyOf(slice.key) ?? slice.label ?? slice.key ?? '',
          count: slice.value,
        ),
    ];
    return DashboardOrderStages(
      placed: model.total > 0 ? model.total : stages.fold(0, (sum, s) => sum + s.count),
      stages: stages,
      awaitingProcessing: model.awaitingProcessing,
      inDelivery: model.inDelivery,
      delivery: DashboardOrderRate.from(model.deliverySuccess),
      cancellation: DashboardOrderRate.from(model.cancellation),
      returns: DashboardOrderRate.from(model.returns),
    );
  }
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

  /// Translation key of the stage's name for the stages the app knows,
  /// else the server's own label.
  final String label;
  final int count;

  const DashboardOrderStage({required this.key, required this.label, this.count = 0});

  /// The app's translation key for a stage [key], so the name follows the
  /// app's language; null for stages it doesn't know.
  static String? labelKeyOf(String? key) => switch (key) {
        pending => 'dash_stage_pending',
        processing => 'dash_stage_processing',
        shipped => 'dash_stage_shipped',
        delivered => 'dash_stage_delivered',
        returned => 'dash_stage_returned',
        cancelled || 'canceled' => 'dash_stage_cancelled',
        _ => null,
      };
}

/// "[done] of [total]" and its share ([rate], 0–1). A null [rate] reads
/// "N/A": nothing to divide by.
class DashboardOrderRate {
  final int done;
  final int total;
  final double? rate;

  const DashboardOrderRate({this.done = 0, this.total = 0, this.rate});

  factory DashboardOrderRate.of(int done, int total) =>
      DashboardOrderRate(done: done, total: total, rate: total == 0 ? null : done / total);

  /// The server's rate, its numerator and denominator.
  factory DashboardOrderRate.from(DashboardRateModel? model) => model == null
      ? const DashboardOrderRate()
      : DashboardOrderRate(done: model.numerator, total: model.denominator, rate: model.fraction);
}

/// 0.929 → "92.9%"; null (nothing to divide by) stays null.
String? percentText(double? rate) => rate == null ? null : '${(rate * 100).toStringAsFixed(1)}%';
