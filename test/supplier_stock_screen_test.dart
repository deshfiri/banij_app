import 'package:bbnij/feature/business/model/supplier_stock_model.dart';
import 'package:bbnij/feature/business/presentation/controllers/supplier_stock_controller.dart';
import 'package:bbnij/feature/business/presentation/supplier_stock_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'supplier stock screen renders responsively (${dark ? 'dark' : 'light'})',
      (tester) async {
        tester.view.physicalSize = const Size(320, 900) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final controller = SupplierStockController()
          ..offers = const [
            SupplierStockOfferModel(
              id: 'offer-1',
              productName: 'Cheryl Moon',
              variant: 'Medium',
              availableQuantity: 2,
              hasPendingUpdate: true,
              recentUpdates: [
                SupplierStockUpdateModel(
                  quantity: 2,
                  status: 'pending',
                  createdAt: '2026-12-02T00:00:00Z',
                ),
              ],
            ),
          ];
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => GetMaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              home: SupplierStockScreen(controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cheryl Moon'), findsOneWidget);
        expect(find.byType(TextFormField), findsNWidgets(2));
        expect(find.text('supplier_stock_submit_update'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
