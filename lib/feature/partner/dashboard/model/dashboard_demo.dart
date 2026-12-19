import 'package:flutter/foundation.dart';

import 'dashboard_order_stages.dart';
import 'dashboard_spend_summary.dart';

/// Shows sample spending and orders on the dashboard (the home card and
/// the Spending & orders screen) wherever the account's own figures would
/// leave a section empty, so every chart can be seen while testing the
/// design.
///
/// Off by default, so the dashboard shows the account's own `/dashboard`
/// figures. Turn it on with `--dart-define=DEMO_DASHBOARD=true`, e.g.
/// `flutter run --dart-define=DEMO_DASHBOARD=true`. Never on in release
/// builds.
const bool kDashboardDemo = !kReleaseMode && bool.fromEnvironment('DEMO_DASHBOARD');

/// [real] when it fills every section — something paid, monthly figures
/// and a breakdown — or the demo is off; otherwise six months of sample
/// spending ending this month.
DashboardSpendSummary spendOrDemo(DashboardSpendSummary real, {DateTime? now}) {
  final complete = real.hasSpend && real.points.any((p) => p.value > 0) && real.slices.isNotEmpty;
  return kDashboardDemo && !complete ? demoSpendSummary(now: now) : real;
}

/// [real] when it has orders (or the demo is off); otherwise sample orders.
/// Null hides the card.
DashboardOrderStages? orderStagesOrDemo(DashboardOrderStages? real) =>
    kDashboardDemo && (real == null || real.placed == 0) ? demoOrderStages() : real;

/// Six months of sample spending ending in [now]'s month; the months,
/// the breakdown and the total all add up to ৳48,600.
DashboardSpendSummary demoSpendSummary({DateTime? now}) {
  final month = (now ?? DateTime.now()).month;
  final label = [for (var back = 5; back >= 0; back--) _months[(month - 1 - back) % 12]];
  return DashboardSpendSummary(
    totalFormatted: '৳48,600.00',
    total: 48600,
    months: 6,
    points: [
      DashboardSpendItem(label: label[0], value: 3200, formatted: '৳3,200.00'),
      DashboardSpendItem(label: label[1], value: 5400, formatted: '৳5,400.00'),
      DashboardSpendItem(label: label[2], value: 4100, formatted: '৳4,100.00'),
      DashboardSpendItem(label: label[3], value: 9800, formatted: '৳9,800.00'),
      DashboardSpendItem(label: label[4], value: 12600, formatted: '৳12,600.00'),
      DashboardSpendItem(label: label[5], value: 13500, formatted: '৳13,500.00'),
    ],
    slices: const [
      DashboardSpendItem(label: 'Wholesale', value: 26400, formatted: '৳26,400.00'),
      DashboardSpendItem(label: 'Package', value: 12000, formatted: '৳12,000.00'),
      DashboardSpendItem(label: 'Website', value: 6400, formatted: '৳6,400.00'),
      DashboardSpendItem(label: 'Hosting', value: 3800, formatted: '৳3,800.00'),
    ],
  );
}

/// 48 sample orders: 26 delivered and 2 returned of 28 finished deliveries,
/// 4 cancelled, the rest on their way.
DashboardOrderStages demoOrderStages() => DashboardOrderStages.fromStages(
      placed: 48,
      stages: const [
        DashboardOrderStage(key: DashboardOrderStage.pending, label: 'dash_stage_pending', count: 3),
        DashboardOrderStage(key: DashboardOrderStage.processing, label: 'dash_stage_processing', count: 6),
        DashboardOrderStage(key: DashboardOrderStage.shipped, label: 'dash_stage_shipped', count: 7),
        DashboardOrderStage(key: DashboardOrderStage.delivered, label: 'dash_stage_delivered', count: 26),
        DashboardOrderStage(key: DashboardOrderStage.returned, label: 'dash_stage_returned', count: 2),
        DashboardOrderStage(key: DashboardOrderStage.cancelled, label: 'dash_stage_cancelled', count: 4),
      ],
    );

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
