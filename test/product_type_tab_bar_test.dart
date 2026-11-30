import 'package:bbnij/feature/dashboard/presentation/widgets/products/product_list_type.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/products/product_type_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required double width, required ValueChanged<ProductListType> onSelected}) {
    tester.view.physicalSize = Size(width, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: ProductTypeTabBar(selectedType: ProductListType.all, onSelected: onSelected),
            ),
          ),
        ),
      ),
    );
  }

  test('only All Products and My Products', () {
    expect(ProductListType.values, [ProductListType.all, ProductListType.myProducts]);
    expect(ProductListType.all.isCatalog, isTrue);
    expect(ProductListType.myProducts.isCatalog, isFalse);
  });

  for (final width in [320.0, 375.0, 768.0]) {
    testWidgets('two equal tabs, no overflow at ${width.toInt()}px; tapping switches', (tester) async {
      ProductListType? selected;
      await pump(tester, width: width, onSelected: (type) => selected = type);

      expect(find.text('All Products'), findsOneWidget);
      expect(find.text('My Products'), findsOneWidget);
      expect(find.text('Wholesale'), findsNothing);
      expect(find.text('Dropshipping'), findsNothing);
      expect(tester.takeException(), isNull);

      final all = tester.getSize(find.ancestor(of: find.text('All Products'), matching: find.byType(Expanded)));
      final mine = tester.getSize(find.ancestor(of: find.text('My Products'), matching: find.byType(Expanded)));
      expect(all.width, closeTo(mine.width, 0.5));

      await tester.tap(find.text('My Products'));
      expect(selected, ProductListType.myProducts);
    });
  }
}
