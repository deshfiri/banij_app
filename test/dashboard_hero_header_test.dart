import 'package:bbnij/common_widget/hero_shell.dart';
import 'package:bbnij/constants/color.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/dashboard_hero_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('GreetingPeriod.resolve', () {
    test('uses the API period when given', () {
      expect(GreetingPeriod.resolve('Morning'), GreetingPeriod.morning);
      expect(GreetingPeriod.resolve('afternoon'), GreetingPeriod.afternoon);
      expect(GreetingPeriod.resolve('evening'), GreetingPeriod.evening);
      expect(GreetingPeriod.resolve('night'), GreetingPeriod.night);
    });

    test('falls back to the local time', () {
      GreetingPeriod at(int hour) => GreetingPeriod.resolve(null, now: DateTime(2026, 1, 1, hour));
      expect(at(5), GreetingPeriod.morning);
      expect(at(11), GreetingPeriod.morning);
      expect(at(12), GreetingPeriod.afternoon);
      expect(at(16), GreetingPeriod.afternoon);
      expect(at(17), GreetingPeriod.evening);
      expect(at(20), GreetingPeriod.evening);
      expect(at(21), GreetingPeriod.night);
      expect(at(2), GreetingPeriod.night);
    });

    test('each period has its own icon', () {
      expect(GreetingPeriod.values.map((p) => p.icon).toSet(), hasLength(4));
    });
  });

  test('toneColor maps standing tones to status colours', () {
    expect(HeroStatusPill.toneColor('success'), successGreen);
    expect(HeroStatusPill.toneColor(null), successGreen);
    expect(HeroStatusPill.toneColor('warning'), warningYellow);
    expect(HeroStatusPill.toneColor('pending_review'), warningYellow);
    expect(HeroStatusPill.toneColor('danger'), errorRed);
    expect(HeroStatusPill.toneColor('suspended'), errorRed);
    expect(HeroStatusPill.toneColor('info'), infoBlue);
  });

  for (final dark in [false, true]) {
    testWidgets('renders without overflow on a small phone (${dark ? 'dark' : 'light'})', (tester) async {
      tester.view.physicalSize = const Size(320, 400) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      var unreadTaps = 0;
      await tester.pumpWidget(GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: Scaffold(
          body: Column(children: [
            DashboardHeroHeader(
              greeting: GreetingPeriod.night,
              title: 'A very long customer business name that must not overflow',
              statusLabel: 'Needs attention',
              statusTone: 'warning',
              unreadCount: 14,
              avatarName: 'Rahim Uddin',
              onMenu: () {},
              onNotifications: () => unreadTaps++,
              onProfile: () {},
              metrics: const [
                DashboardHeroMetric(title: 'Wallet balance', value: '৳123,456,789.00'),
                DashboardHeroMetric(title: 'Total paid', value: ''),
              ],
            ),
          ]),
        ),
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('RU'), findsOneWidget);
      expect(find.byIcon(Icons.bedtime_rounded), findsOneWidget);
      expect(find.text('9+'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      expect(unreadTaps, 1);
    });
  }
}
