import 'package:bbnij/feature/dashboard/model/my_product_model.dart';
import 'package:bbnij/feature/dashboard/model/my_product_website_model.dart';
import 'package:bbnij/feature/dashboard/presentation/controllers/my_product_websites_controller.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/commerce/add_to_website_sheet.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/website/website_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount) => {'amount': amount, 'currency': 'BDT', 'formatted': '৳$amount'};

final product = ProductItemModel.fromJson({
  'slug': 'basmati-rice-25kg',
  'name': 'Premium Basmati Rice 25kg',
  'wholesale': {'price': money('2100.00'), 'min_order_quantity': 2},
  'partner_selling': {
    'suggested_selling_price': money('2450.00'),
    'minimum_selling_price': money('2300.00'),
    'maximum_selling_price': money('2600.00'),
  },
  'ownership': {
    'totals': {'purchased': 4, 'available': 2},
    'storefronts': [
      {'website': 'W1', 'name': 'Rahim Store', 'published': true},
    ],
  },
});

WebsiteListItem site(String id, String name, {String status = 'active'}) => WebsiteListItem(
  id: id,
  name: name,
  host: '${name.toLowerCase().replaceAll(' ', '')}.feriwala.shop',
  account: name,
  status: status,
  statusKey: status,
  connection: 'Healthy',
  lastSynced: 'Never',
);

/// Records `PUT /my-products/{product}/websites/{website}` calls.
class FakeStorefronts {
  final calls = <String>[];
  String? failWith;

  Future<MyProductWebsiteResult> set(String product, String website, {required bool published, String? price}) async {
    calls.add('$product:$website:$published:${price ?? ''}');
    if (failWith != null) throw Exception(failWith);
    return MyProductWebsiteResult.fromJson(
      {
        'product': product,
        'website': website,
        'published': published,
        'price': published ? money(price == null || price.isEmpty ? '2450.00' : price) : null,
      },
      website: website,
      published: published,
    );
  }
}

MyProductWebsitesController controllerWith(FakeStorefronts fake, {List<WebsiteListItem>? websites}) =>
    MyProductWebsitesController(
      product,
      loadWebsites: () async =>
          websites ??
          [
            site('W1', 'Rahim Store'),
            site('W2', 'Nasrin Fashion'),
            site('W3', 'New Shop', status: 'setup_pending'),
            const WebsiteListItem(
              name: 'Package slot',
              host: '-',
              account: '-',
              status: 'Setup pending',
              connection: '-',
              lastSynced: '-',
            ),
          ],
      setOnWebsite: fake.set,
    );

void main() {
  group('where the product is on sale (ownership.storefronts)', () {
    test('matched by id, host, or name when nothing else is given', () {
      expect(MyProductStorefronts.isOnSale([{'website': 'W1'}], id: 'W1'), isTrue);
      expect(MyProductStorefronts.isOnSale([{'website': {'id': 'W1'}}], id: 'W1'), isTrue);
      expect(MyProductStorefronts.isOnSale([{'host': 'https://rahim.feriwala.shop'}], id: 'W9', host: 'rahim.feriwala.shop'), isTrue);
      expect(MyProductStorefronts.isOnSale([{'name': 'Rahim Store'}], id: 'W9', name: 'Rahim Store'), isTrue);
      expect(MyProductStorefronts.isOnSale([{'website': 'W2', 'name': 'Rahim Store'}], id: 'W1', name: 'Rahim Store'), isFalse);
      expect(MyProductStorefronts.isOnSale([{'website': 'W1', 'published': false}], id: 'W1'), isFalse);
      expect(MyProductStorefronts.isOnSale(const [], id: 'W1'), isFalse);
    });
  });

  group('MyProductWebsitesController', () {
    test('loads websites that exist; on sale from ownership', () async {
      final c = controllerWith(FakeStorefronts());
      await c.load();
      expect(c.websites.map((w) => w.id), ['W1', 'W2', 'W3']);
      expect(c.isOnSale(c.websites[0]), isTrue);
      expect(c.isOnSale(c.websites[1]), isFalse);
    });

    test('put on sale with a price, then take it off', () async {
      final fake = FakeStorefronts();
      final c = controllerWith(fake);
      await c.load();
      final nasrin = c.websites[1];

      expect(await c.putOnSale(nasrin, price: '2500'), isNull);
      expect(fake.calls.last, 'basmati-rice-25kg:W2:true:2500');
      expect(c.isOnSale(nasrin), isTrue);
      expect(c.priceOn('W2'), '৳2500');

      expect(await c.takeOffSale(nasrin), isNull);
      expect(fake.calls.last, 'basmati-rice-25kg:W2:false:');
      expect(c.isOnSale(nasrin), isFalse);
    });

    test('the server refuses: its message, nothing changes', () async {
      final fake = FakeStorefronts()..failWith = 'The price must be between ৳2300.00 and ৳2600.00.';
      final c = controllerWith(fake);
      await c.load();
      expect(await c.putOnSale(c.websites[1], price: '9999'), 'The price must be between ৳2300.00 and ৳2600.00.');
      expect(c.isOnSale(c.websites[1]), isFalse);
      expect(c.isBusy('W2'), isFalse);
    });

    test('a website awaiting approval and a bad price never reach the server', () async {
      final fake = FakeStorefronts();
      final c = controllerWith(fake);
      await c.load();
      expect(await c.putOnSale(c.websites[2]), contains('Admin has not approved'));
      expect(await c.putOnSale(c.websites[1], price: '12.345'), isNotNull);
      expect(fake.calls, isEmpty);
    });

    test('price check', () {
      expect(MyProductWebsitesController.validatePrice(''), isNull);
      expect(MyProductWebsitesController.validatePrice('1250'), isNull);
      expect(MyProductWebsitesController.validatePrice('1250.50'), isNull);
      expect(MyProductWebsitesController.validatePrice('1,250'), isNotNull);
      expect(MyProductWebsitesController.validatePrice('12.345'), isNotNull);
    });
  });

  testWidgets('sheet: websites, add with a price, approval lock', (tester) async {
    tester.view.physicalSize = const Size(320, 900) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final fake = FakeStorefronts();
    final c = controllerWith(fake);
    var changed = 0;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => GetMaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: AddToWebsiteSheet(controller: c, onChanged: () => changed++),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('Rahim Store'), findsOneWidget);
    expect(find.text('On sale'), findsOneWidget); // Rahim Store
    expect(find.text('Awaiting approval'), findsOneWidget); // New Shop
    expect(find.text('Package slot'), findsNothing);
    expect(find.text('Allowed: ৳2300.00 – ৳2600.00'), findsOneWidget);

    // A bad price is caught before anything is sent.
    await tester.enterText(find.byType(TextField), '12.345');
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Enter a price like 1250 or 1250.50.'), findsOneWidget);
    expect(fake.calls, isEmpty);

    await tester.enterText(find.byType(TextField), '2500');
    await tester.tap(find.text('Add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(fake.calls, ['basmati-rice-25kg:W2:true:2500']);
    expect(find.text('On sale'), findsNWidgets(2));
    expect(find.text('Selling at ৳2500'), findsOneWidget);
    expect(changed, 1);

    // Let the toast run out.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
