import 'package:bbnij/feature/dashboard/model/my_product_model.dart';
import 'package:bbnij/feature/dashboard/presentation/product_detail_screen.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/commerce/my_product_ownership_card.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/products/product_card_data.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/products/product_grid_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount) => {'amount': amount, 'currency': 'BDT', 'formatted': '৳$amount'};

/// A `GET /my-products` item.
final owned = ProductItemModel.fromJson({
  'slug': 'basmati-rice-25kg',
  'name': 'Premium Basmati Rice 25kg',
  'sku': 'RICE-25',
  'category': 'Groceries',
  'purchased': '4',
  'wholesale': {'price': money('2100.00'), 'min_order_quantity': 2, 'in_stock': '120'},
  'partner_selling': {
    'suggested_selling_price': money('2450.00'),
    'minimum_selling_price': money('2300.00'),
    'maximum_selling_price': money('2600.00'),
  },
  'ownership': {
    'totals': {'purchased': 4, 'available': 2, 'reserved': 1, 'sold': 1, 'unavailable': 0},
    'units': [
      {'sku': 'RICE-25-A', 'variant': {'size': '25kg', 'grade': 'A'}, 'purchased': 3, 'available': 2},
      {'sku': 'RICE-25-B', 'variant': 'Grade B', 'purchased': 1, 'available': 0},
    ],
    'storefronts': [
      {'name': 'Rahim Store'},
    ],
  },
});

Future<void> pumpPhone(WidgetTester tester, Widget home, {bool dark = false, double width = 360}) async {
  tester.view.physicalSize = Size(width, 2000) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => GetMaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: home,
    ),
  ));
  await tester.pump();
}

void main() {
  test('owned units, approximate value and route arguments', () {
    expect(owned.ownedUnits, 4);
    expect(MyProductOwnershipCard.approxPurchaseValue(owned), '৳8,400.00');
    expect(MyProductOwnershipCard.approxPurchaseValue(ProductItemModel.fromJson({'name': 'x'})), isNull);
    expect(ProductItemModel.fromJson({'purchased': '7'}).ownedUnits, 7);

    expect(ProductDetailArgs.from(owned)!.isOwned, isFalse); // catalog shape
    expect(ProductDetailArgs.from(ProductDetailArgs(owned, isOwned: true))!.isOwned, isTrue);
    expect(ProductDetailArgs.from(null), isNull);
  });

  for (final dark in [false, true]) {
    testWidgets('My Products details: purchase, stock, Order again and Add to my website (${dark ? 'dark' : 'light'})', (tester) async {
      await pumpPhone(tester, ProductDetailScreen(product: owned, isOwned: true), dark: dark, width: 320);
      expect(tester.takeException(), isNull);
      expect(find.text('Order again'), findsOneWidget);
      expect(find.text('Order now'), findsOneWidget);
      expect(find.text('Add to cart'), findsOneWidget);
      expect(find.text('Sell on your website'), findsOneWidget);
      expect(find.text('Add to my website'), findsOneWidget);
      expect(find.text('Your purchase'), findsOneWidget);
      expect(find.text('৳8,400.00'), findsOneWidget);
      expect(find.text('Your stock'), findsOneWidget);
      expect(find.text('25kg · A'), findsOneWidget);
      expect(find.text('৳2450.00'), findsOneWidget);
      expect(find.textContaining('Rahim Store'), findsOneWidget);
      expect(find.text('View invoice'), findsOneWidget);
    });
  }

  testWidgets('My Products details: not buyable wholesale now, so no Order again', (tester) async {
    final notBuyable = ProductItemModel.fromJson({'slug': 'old-item', 'name': 'Old item', 'purchased': '2'});
    await pumpPhone(tester, ProductDetailScreen(product: notBuyable, isOwned: true), width: 320);
    expect(tester.takeException(), isNull);
    expect(find.text('Order again'), findsNothing);
    expect(find.text('This product can not be ordered right now.'), findsOneWidget);
    expect(find.text('Add to my website'), findsOneWidget);
  });

  testWidgets('My Products card: owned units and View details instead of Add to cart', (tester) async {
    final card = ProductCardData.from(owned)!;
    await pumpPhone(
      tester,
      Scaffold(
        body: Center(
          child: SizedBox(width: 170, height: ProductGridCard.extent, child: ProductGridCard(product: card, isOwned: true)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('View details'), findsOneWidget);
    expect(find.text('Add to cart'), findsNothing);
    expect(find.text('Owned: 4'), findsOneWidget);
  });
}
