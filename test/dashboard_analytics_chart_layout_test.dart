import 'package:bbnij/feature/dashboard/presentation/widgets/dashboard_analytics_chart_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpChartLayout(WidgetTester tester, {required Size size}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        home: Scaffold(
          body: DashboardAnalyticsChartLayout(
            paidCard: const SizedBox(
              key: Key('paid-chart'),
              height: 100,
              child: ColoredBox(color: Colors.red),
            ),
            breakdownCard: const SizedBox(
              key: Key('breakdown-chart'),
              height: 150,
              child: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('keeps charts side-by-side at narrow widths', (tester) async {
    await pumpChartLayout(tester, size: const Size(375, 812));

    final paidRect = tester.getRect(find.byKey(const Key('paid-chart')));
    final breakdownRect = tester.getRect(
      find.byKey(const Key('breakdown-chart')),
    );
    expect(paidRect.right, lessThan(breakdownRect.left));
    expect(paidRect.width, breakdownRect.width);
    expect(paidRect.height, breakdownRect.height);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps charts side-by-side at wide widths', (tester) async {
    await pumpChartLayout(tester, size: const Size(800, 812));

    final paidRect = tester.getRect(find.byKey(const Key('paid-chart')));
    final breakdownRect = tester.getRect(
      find.byKey(const Key('breakdown-chart')),
    );
    expect(paidRect.right, lessThan(breakdownRect.left));
    expect(paidRect.height, breakdownRect.height);
    expect(tester.takeException(), isNull);
  });
}
