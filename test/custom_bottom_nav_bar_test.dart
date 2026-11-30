import 'package:bbnij/feature/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Future<void> pumpBar(WidgetTester tester, {required bool isSupplier, required int index, void Function(int)? onTap}) async {
  tester.view.physicalSize = const Size(320, 640) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => GetMaterialApp(
      home: Scaffold(
        bottomNavigationBar: CustomBottomNavBar(isSupplier: isSupplier, currentIndex: index, onTap: onTap ?? (_) {}),
      ),
    ),
  ));
}

void main() {
  testWidgets('supplier bar shows Operations with the truck icon at index 3', (tester) async {
    int? tapped;
    await pumpBar(tester, isSupplier: true, index: 0, onTap: (i) => tapped = i);
    expect(tester.takeException(), isNull);
    expect(find.text('operations'.tr), findsOneWidget);
    expect(find.text('business'.tr), findsNothing);
    expect(find.byIcon(Icons.local_shipping_outlined), findsOneWidget);
    await tester.tap(find.text('operations'.tr));
    expect(tapped, 3);
  });

  testWidgets('active Operations tab uses the filled truck', (tester) async {
    await pumpBar(tester, isSupplier: true, index: 3);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.local_shipping_rounded), findsOneWidget);
  });

  testWidgets('user bar keeps Business', (tester) async {
    await pumpBar(tester, isSupplier: false, index: 0);
    expect(find.text('business'.tr), findsOneWidget);
    expect(find.text('operations'.tr), findsNothing);
    expect(find.byIcon(Icons.local_shipping_outlined), findsNothing);
  });

  testWidgets('user bar: settings icon in the center, tap reports index 2', (tester) async {
    int? tapped;
    await pumpBar(tester, isSupplier: false, index: 0, onTap: (i) => tapped = i);
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings_rounded));
    expect(tapped, 2);
  });

  testWidgets('supplier bar keeps the "+" artwork in the center', (tester) async {
    await pumpBar(tester, isSupplier: true, index: 0);
    expect(find.byIcon(Icons.settings_rounded), findsNothing);
    expect(find.bySemanticsLabel('Quick action'), findsOneWidget);
  });
}
