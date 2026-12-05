import 'package:bbnij/common_widget/hero_page_header.dart';
import 'package:bbnij/common_widget/hero_shell.dart';
import 'package:bbnij/common_widget/tab_hero_header.dart';
import 'package:bbnij/feature/account/presentation/widgets/account_hero_header.dart';
import 'package:bbnij/providers/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

Future<double> heightOf(
  WidgetTester tester,
  Widget header, {
  double width = 360,
  bool dark = false,
}) async {
  tester.view.physicalSize = Size(width, 500) * 2;
  tester.view.devicePixelRatio = 2;
  await tester.pumpWidget(
    ChangeNotifierProvider<NotificationProvider>(
      create: (_) => NotificationProvider(),
      child: GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: Scaffold(body: Column(children: [header])),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
  return tester.getSize(find.byType(TabHeroHeader)).height;
}

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        .resetPhysicalSize();
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        .resetDevicePixelRatio();
  });

  test('initialsOf', () {
    expect(HeroAvatar.initialsOf('Rahim Uddin'), 'RU');
    expect(HeroAvatar.initialsOf('mr alex As'), 'MA');
    expect(HeroAvatar.initialsOf('mr'), 'M');
    expect(HeroAvatar.initialsOf('  '), '');
  });

  for (final dark in [false, true]) {
    testWidgets(
      'Finance, Business and Account headers are the same height (${dark ? 'dark' : 'light'})',
      (tester) async {
        final finance = await heightOf(
          tester,
          TabHeroHeader(
            title: 'Finance',
            subtitle: 'Manage your invoices and payment receipts in one place.',
            icon: Icons.account_balance_wallet_rounded,
            trailing: const HeroCountPill(label: 'B2B Billing'),
            onOpenDrawer: () {},
            onProfile: () {},
          ),
          dark: dark,
        );
        final business = await heightOf(
          tester,
          TabHeroHeader(
            title: 'Business',
            subtitle: 'Short',
            icon: Icons.business_center_rounded,
            trailing: const HeroCountPill(label: 'Workspace'),
            onOpenDrawer: () {},
            onProfile: () {},
          ),
          dark: dark,
        );
        final account = await heightOf(
          tester,
          AccountHeroHeader(
            fallbackName:
                'A very long customer name that keeps going and going',
            fallbackEmail: 'someone.with.a.long.address@example-company.com.bd',
            onBack: () {},
          ),
          dark: dark,
        );
        expect(business, finance);
        expect(account, finance);
        expect(find.text('AG'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      },
    );
  }

  testWidgets('still fits with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await heightOf(
      tester,
      TabHeroHeader(
        title: 'Finance',
        subtitle: 'Manage your invoices and payment receipts in one place, with a longer subtitle.',
        icon: Icons.account_balance_wallet_rounded,
        trailing: const HeroCountPill(label: 'B2B Billing'),
        onOpenDrawer: () {},
        onProfile: () {},
      ),
      width: 320,
    );
  });

  // A tab and the screens it opens share one header size, on any phone, at
  // any text size and under a status bar.
  for (final (width, textScale) in [(320.0, 1.0), (360.0, 1.0), (390.0, 1.3), (430.0, 1.0)]) {
    testWidgets('tab header matches the page header (w$width, text ×$textScale)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.padding = const FakeViewPadding(top: 47 * 2);
      addTearDown(tester.view.resetPadding);

      final tab = await heightOf(
        tester,
        TabHeroHeader(
          title: 'Operations',
          subtitle: 'Listings, stock, allocated orders and fulfilment.',
          icon: Icons.local_shipping_rounded,
          trailing: const HeroCountPill(label: 'Supplier'),
          onOpenDrawer: () {},
          onProfile: () {},
        ),
        width: width,
      );

      // The supplier's Account / Profile header (avatar, name, email, status).
      final account = await heightOf(
        tester,
        const AccountHeroHeader(fallbackName: 'Rahim Traders', fallbackEmail: 'rahim@example.com'),
        width: width,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
          child: GetMaterialApp(
            home: Scaffold(
              body: Column(children: [HeroPageHeader(title: 'Stock & availability', subtitle: 'Keep your offers up to date.')]),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final page = tester.getSize(find.byType(HeroPageHeader)).height;
      expect(page, moreOrLessEquals(tab, epsilon: 0.01));
      expect(page, moreOrLessEquals(account, epsilon: 0.01));
    });
  }
}
