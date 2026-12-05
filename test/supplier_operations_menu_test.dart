import 'package:bbnij/feature/business/presentation/widgets/supplier_operations/supplier_operation_items.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_operations/supplier_operations_menu.dart';
import 'package:bbnij/helpers/all_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  test('operations follow the supplier portal order', () {
    expect(SupplierOperationItem.all.map((i) => i.titleKey), [
      'supplier_op_listings',
      'supplier_op_batches',
      'supplier_op_products',
      'supplier_op_stock',
      'supplier_op_allocations',
      'supplier_op_fulfilment',
      'supplier_op_addresses',
      'supplier_op_kyc',
    ]);
    expect(
      SupplierOperationItem.all[2].routeName,
      Routes.supplierMyProductsScreen,
    );
    expect(SupplierOperationItem.all[3].routeName, Routes.supplierStockScreen);
    expect(SupplierOperationItem.all[4].routeName, Routes.supplierAllocationsScreen);
    expect(SupplierOperationItem.all[5].routeName, Routes.supplierFulfilmentScreen);
    expect(SupplierOperationItem.all.last.routeName, Routes.supplierKycScreen);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'menu enables every available operation route (${dark ? 'dark' : 'light'})',
      (tester) async {
        tester.view.physicalSize = const Size(320, 900) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => GetMaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              home: const Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: SupplierOperationsMenu(
                    items: SupplierOperationItem.all,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        for (final item in SupplierOperationItem.all) {
          expect(find.text(item.titleKey.tr), findsOneWidget);
          expect(find.byIcon(item.icon), findsOneWidget);
        }
        // Every operation opens an app screen.
        expect(find.byType(InkWell), findsNWidgets(SupplierOperationItem.all.length));
        expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      },
    );
  }
}
