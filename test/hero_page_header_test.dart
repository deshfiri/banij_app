import 'package:bbnij/common_widget/hero_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final variants = <String, HeroPageHeader>{
    'short subtitle': const HeroPageHeader(title: 'Addresses', subtitle: 'Your saved addresses.'),
    'long subtitle': const HeroPageHeader(
      title: 'Subscription',
      subtitle: 'Which package you are on, what it offers, and when it renews, plus everything that '
          'changed on your plan over the last few months and what happens next.',
    ),
    'no subtitle': const HeroPageHeader(title: 'Profile'),
    'action + badge': HeroPageHeader(
      title: 'Wallet with a very long title that has to be cut off',
      subtitle: 'What your account holds, and every movement behind it.',
      badge: const Text('Healthy'),
      trailing: HeroActionButton(icon: Icons.add_rounded, label: 'Top Up', onTap: () {}),
    ),
  };

  for (final width in [360.0, 390.0, 800.0]) {
    testWidgets('every header is the same height at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 900) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final heights = <String, double>{};
      for (final entry in variants.entries) {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(body: Column(children: [entry.value, const Expanded(child: SizedBox())])),
        ));
        heights[entry.key] = tester.getSize(find.byType(HeroPageHeader)).height;
        expect(tester.takeException(), isNull, reason: '${entry.key} overflowed');
      }
      expect(heights.values.toSet(), hasLength(1), reason: '$heights');
    });
  }

  testWidgets('large accessibility text grows the header without overflowing', (tester) async {
    for (final entry in variants.entries) {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 900), textScaler: TextScaler.linear(1.3)),
          child: Scaffold(body: Column(children: [entry.value, const Expanded(child: SizedBox())])),
        ),
      ));
      expect(tester.takeException(), isNull, reason: '${entry.key} overflowed at 130% text');
    }
  });

  testWidgets('a bottom slot (search row) adds to the header below the title block', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: Column(children: [HeroPageHeader(title: 'Orders', subtitle: 'All orders')])),
    ));
    final plain = tester.getSize(find.byType(HeroPageHeader)).height;
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Column(
          children: [HeroPageHeader(title: 'Orders', subtitle: 'All orders', bottom: SizedBox(height: 44))],
        ),
      ),
    ));
    expect(tester.getSize(find.byType(HeroPageHeader)).height, greaterThan(plain));
  });

  testWidgets('back button pops the route', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const Scaffold(body: HeroPageHeader(title: 'Second'))),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  });
}
