import 'package:bbnij/constants/color.dart';
import 'package:bbnij/feature/partner_website/data/partner_website_api.dart';
import 'package:bbnij/feature/partner_website/model/partner_website_models.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/choose_products_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_categories_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_detail_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_products_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/website_detail_screen.dart';
import 'package:bbnij/feature/partner_website/presentation/website_products_screen.dart';
import 'package:bbnij/feature/partner_website/presentation/widgets/edit_website_product_sheet.dart';
import 'package:bbnij/feature/partner_website/presentation/widgets/website_detail/website_overview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount) => {
  'amount': amount,
  'currency': 'BDT',
  'formatted': '৳$amount',
};

Map<String, dynamic> websiteJson({
  bool paid = false,
  String status = 'active',
}) => {
  'id': 'W1',
  'name': 'Adil BD Mart',
  'host': 'adilbdmart.com',
  'status': status,
  'status_label': status == 'maintenance' ? 'Maintenance' : 'Active',
  'connection': {
    'health': 'healthy',
    'health_label': 'Healthy',
    'last_synced_at': '2026-11-30T11:28:20+06:00',
  },
  'lifecycle': {'maintenance_message': null},
  // Keyed object, as the spec describes the collection.
  'charges': {
    'C1': {
      'id': 'C1',
      'type': 'setup',
      'type_label': 'Setup fee',
      'status': paid ? 'paid' : 'pending',
      'status_label': paid ? 'Paid' : 'Pending',
      'amount': money('1500.00'),
      'due_at': '2026-12-05T00:00:00+06:00',
      if (paid) 'paid_at': '2026-11-30T10:00:00+06:00',
    },
  },
  'domains': [
    {
      'id': 'D1',
      'domain': 'adilbdmart.com',
      'status': 'active',
      'status_label': 'Active',
      'registered_at': '2026-11-11',
      'expires_at': '2027-11-11',
      'days_remaining': 346,
      'fee': money('1200.00'),
    },
  ],
  'hostings': [],
  'history': [
    {
      'previous_status': 'development',
      'new_status': 'active',
      'new_status_label': 'Active',
      'changed_at': '2026-11-17T15:06:05+06:00',
      'note': 'Storefront connected',
    },
  ],
};

Map<String, dynamic> productJson(
  String id, {
  String status = 'selected',
  String price = '570.00',
  bool locked = false,
}) => {
  'id': id,
  'product': {
    'id': 'P$id',
    'name': 'Portable Password Lock | Combination Security Locker',
    'sku': 'SDLE8QXXJ',
    'image': null,
  },
  'status': status,
  'status_label': status[0].toUpperCase() + status.substring(1),
  'sync_status': 'synchronised',
  'sync_label': 'Synchronised',
  'last_synced_at': '2026-11-30T11:28:18+06:00',
  'price': money(price),
  'promotional_price': null,
  'promotion_applies': false,
  'is_featured': false,
  'display_order': 0,
  'category': null,
  'terms': {
    'allows_user_pricing': !locked,
    'minimum': money('500.00'),
    'maximum': money('900.00'),
    'suggested': money('650.00'),
    'locked_fields': locked ? ['promo_title'] : [],
  },
};

/// In-memory API for controllers and screens.
class FakeApi implements PartnerWebsiteApi {
  Map<String, dynamic> website = websiteJson();
  final List<Map<String, dynamic>> productItems = [
    productJson('S1', status: 'published'),
    productJson('S2'),
  ];
  List<WebsiteCategory> categoryList = const [
    WebsiteCategory(id: 'K1', name: 'Gadgets', productsCount: 2),
    WebsiteCategory(id: 'K2', name: 'Kitchen'),
    WebsiteCategory(id: 'K3', name: 'Lighting'),
  ];
  int? publishLimit = 200;
  bool failReorder = false;
  bool alreadySelected = false;
  final calls = <String>[];

  /// `GET` of the website's products, counted.
  int productsCalls = 0;

  @override
  Future<WebsiteDetail> detail(String id) async => WebsiteDetail.fromJson({
    'data': website,
    'wallet': {'available': money('2000.00'), 'currency': 'BDT'},
    'can': {'pay': true, 'manage': true},
  });

  @override
  Future<WebsiteDetail> payCharge(WebsiteDetail d, String charge) async {
    calls.add('pay:$charge');
    website = websiteJson(paid: true);
    return WebsiteDetail.fromJson({'data': website}, previous: d);
  }

  @override
  Future<WebsiteDetail> setMaintenance(
    WebsiteDetail d, {
    required bool enabled,
    String? message,
  }) async {
    website = websiteJson(status: enabled ? 'maintenance' : 'active');
    return WebsiteDetail.fromJson({'data': website}, previous: d);
  }

  @override
  Future<WebsiteProductsPage> products(
    String w, {
    String? search,
    String? status,
    String? category,
    int page = 1,
  }) async {
    productsCalls++;
    return WebsiteProductsPage.fromJson({
      'data': productItems,
      'publishing': {
        'limit': publishLimit,
        'used': productItems.where((p) => p['status'] == 'published').length,
        'remaining': publishLimit == null ? null : publishLimit! - 1,
      },
      'statuses': [
        {'value': 'selected', 'label': 'Selected'},
        {'value': 'published', 'label': 'Published'},
        {'value': 'unpublished', 'label': 'Unpublished'},
      ],
      'meta': {'current_page': 1, 'last_page': 1, 'total': productItems.length},
    });
  }

  @override
  Future<WebsiteProduct> setPublished(
    String w,
    String selection, {
    required bool published,
  }) async {
    calls.add('publish:$selection:$published');
    final i = productItems.indexWhere((p) => p['id'] == selection);
    productItems[i] = {
      ...productItems[i],
      'status': published ? 'published' : 'unpublished',
      'status_label': published ? 'Published' : 'Unpublished',
    };
    return WebsiteProduct.fromJson(productItems[i]);
  }

  @override
  Future<WebsiteProduct> updateProduct(
    String w,
    String selection,
    Map<String, dynamic> changes,
  ) async {
    calls.add('update:$selection:${changes.keys.join(',')}');
    final i = productItems.indexWhere((p) => p['id'] == selection);
    productItems[i] = {
      ...productItems[i],
      if (changes['price'] != null) 'price': money(changes['price'] as String),
    };
    return WebsiteProduct.fromJson(productItems[i]);
  }

  @override
  Future<void> removeProduct(String w, String selection) async {
    calls.add('remove:$selection');
    productItems.removeWhere((p) => p['id'] == selection);
  }

  @override
  Future<List<WebsiteCategory>> categories(String w) async => categoryList;

  @override
  Future<List<WebsiteCategory>> reorderCategories(
    String w,
    List<String> order,
  ) async {
    if (failReorder)
      throw const PartnerWebsiteException('The order could not be saved.');
    calls.add('order:${order.join(',')}');
    return [for (final id in order) categoryList.firstWhere((c) => c.id == id)];
  }

  @override
  Future<DropshippingPage> dropshipping({String? search, int page = 1}) async =>
      DropshippingPage.fromJson({
        'data': [
          {
            'slug': 'lamp',
            'name': 'LED Motion Sensor Night Light',
            'sku': '1BM1SAT04',
            'partner_selling': {'suggested_selling_price': money('390.00')},
          },
        ],
        'meta': {'current_page': 1, 'last_page': 1},
      });

  @override
  Future<DropshippingDetail> dropshippingDetail(String slug) async =>
      DropshippingDetail.fromJson({
        'data': {
          'public_id': 'PUB-$slug',
          'can_publish': true,
          'websites': [
            {'id': 'W1', 'name': 'Adil BD Mart', 'selected': alreadySelected},
          ],
        },
      });

  @override
  Future<WebsiteProduct> selectProduct(String w, String publicId) async {
    calls.add('select:$publicId');
    final row = productJson('S9');
    productItems.insert(0, row);
    return WebsiteProduct.fromJson(row);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  bool dark = false,
}) async {
  tester.view.physicalSize = const Size(320, 2400) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: screen,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('Parsing', () {
    test('website detail: keyed charges, terms, wallet and permissions', () {
      final d = WebsiteDetail.fromJson({
        'data': websiteJson(),
        'wallet': {'available': money('2000.00')},
        'can': {'pay': true, 'manage': false},
      });
      expect(d.charges.single.typeLabel, 'Setup fee');
      expect(d.outstandingCharges, hasLength(1));
      expect(d.domains.single.daysRemaining, 346);
      expect(d.walletAvailable!.display, '৳2000.00');
      expect(d.can.pay, isTrue);
      expect(d.can.manage, isFalse);
      expect(d.healthLabel, 'Healthy');
    });

    test('a write response (data only) keeps the wallet and permissions', () {
      final before = WebsiteDetail.fromJson({
        'data': websiteJson(),
        'wallet': {'available': money('2000.00')},
        'can': {'pay': true, 'manage': true},
      });
      final after = WebsiteDetail.fromJson({
        'data': websiteJson(paid: true),
      }, previous: before);
      expect(after.outstandingCharges, isEmpty);
      expect(after.walletAvailable!.display, '৳2000.00');
      expect(after.can.manage, isTrue);
    });

    test('pricing terms: range, suggested and locks', () {
      final p = WebsiteProduct.fromJson(productJson('S1', locked: true));
      expect(p.terms.rangeText, '৳500.00 – ৳900.00');
      expect(p.terms.suggested!.display, '৳650.00');
      expect(p.terms.isLocked('price'), isTrue); // allows_user_pricing false
      expect(p.terms.isLocked('promo_title'), isTrue);
      expect(p.terms.isLocked('display_order'), isFalse);
    });

    test('publishing allowance and dropshipping detail', () {
      expect(
        const PublishingAllowance(limit: 200, used: 200, remaining: 0).isFull,
        isTrue,
      );
      expect(const PublishingAllowance(used: 999).isFull, isFalse); // unlimited
      final detail = DropshippingDetail.fromJson({
        'data': {
          'public_id': 'X',
          'websites': [
            {'id': 'W1', 'selected': true},
          ],
        },
      });
      expect(detail.selectedOnWebsite['W1'], isTrue);
    });

    test('error messages: field error first', () {
      expect(
        PartnerWebsiteApi.messageFor(422, {
          'message': 'Invalid',
          'errors': {
            'price': ['The price must be between ৳500.00 and ৳900.00.'],
          },
        }),
        'The price must be between ৳500.00 and ৳900.00.',
      );
      expect(PartnerWebsiteApi.messageFor(403, null), contains('permission'));
    });
  });

  group('Edit form: only changed keys', () {
    final product = WebsiteProduct.fromJson(productJson('S1'));

    test('no edits, no body', () {
      expect(WebsiteProductEdits.of(product).changesFrom(product), isEmpty);
    });

    test('price as a two-decimal string; promotion and placement', () {
      final base = WebsiteProductEdits.of(product);
      final edits = WebsiteProductEdits(
        price: '600',
        promotionalPrice: '550.5',
        promotionStartsAt: DateTime(2026, 12, 1),
        promotionEndsAt: DateTime(2026, 12, 10),
        promoTitle: '  Winter deal ',
        marketingDescription: base.marketingDescription,
        categoryId: 'K2',
        displayOrder: '3',
        isFeatured: true,
      );
      final changes = edits.changesFrom(product);
      expect(changes['price'], '600.00');
      expect(changes['promotional_price'], '550.50');
      expect(changes['promotion_starts_at'], startsWith('2026-12-01T00:00:00'));
      expect(changes['promotion_ends_at'], startsWith('2026-12-10T23:59:59'));
      expect(changes['promotion_ends_at'], matches(RegExp(r'[+-]\d\d:\d\d$')));
      expect(changes['promo_title'], 'Winter deal');
      expect(changes['website_category_id'], 'K2');
      expect(changes['display_order'], 3);
      expect(changes['is_featured'], isTrue);
      expect(changes.containsKey('marketing_description'), isFalse);
    });

    test('locked fields are never sent', () {
      final locked = WebsiteProduct.fromJson(productJson('S1', locked: true));
      final edits = WebsiteProductEdits.of(locked);
      final changed = WebsiteProductEdits(
        price: '999',
        promotionalPrice: '',
        promotionStartsAt: null,
        promotionEndsAt: null,
        promoTitle: 'New',
        marketingDescription: '',
        categoryId: null,
        displayOrder: edits.displayOrder,
        isFeatured: false,
      );
      expect(changed.changesFrom(locked), isEmpty);
    });

    test('validation', () {
      WebsiteProductEdits with_({
        String price = '600',
        String promo = '',
        DateTime? start,
        DateTime? end,
        String order = '0',
      }) => WebsiteProductEdits(
        price: price,
        promotionalPrice: promo,
        promotionStartsAt: start,
        promotionEndsAt: end,
        promoTitle: '',
        marketingDescription: '',
        categoryId: null,
        displayOrder: order,
        isFeatured: false,
      );
      expect(with_().validate(product.terms), isNull);
      expect(with_(price: '6.555').validate(product.terms), isNotNull);
      expect(with_(promo: 'abc').validate(product.terms), isNotNull);
      expect(
        with_(
          start: DateTime(2026, 12, 10),
          end: DateTime(2026, 12, 1),
        ).validate(product.terms),
        isNotNull,
      );
      expect(with_(order: '200000').validate(product.terms), isNotNull);
    });
  });

  group('Controllers', () {
    test(
      'detail: pay a charge updates the website and keeps the wallet',
      () async {
        final api = FakeApi();
        final c = WebsiteDetailController('W1', api: api);
        await c.load();
        expect(c.detail!.outstandingCharges, hasLength(1));
        expect(await c.payCharge(c.detail!.charges.single), isNull);
        expect(c.detail!.outstandingCharges, isEmpty);
        expect(c.detail!.walletAvailable, isNotNull);
        expect(api.calls, ['pay:C1']);
        expect(await c.setMaintenance(true), isNull);
        expect(c.detail!.inMaintenance, isTrue);
      },
    );

    test(
      'products: publish counts, the limit blocks, remove and edit',
      () async {
        final api = FakeApi();
        final c = WebsiteProductsController('W1', api: api);
        await c.refresh();
        expect(c.products, hasLength(2));
        expect(c.publishing.used, 1);

        final selected = c.products.firstWhere((p) => p.id == 'S2');
        expect(await c.togglePublished(selected), isNull);
        expect(c.products.firstWhere((p) => p.id == 'S2').isPublished, isTrue);
        expect(c.publishing.used, 2);

        expect(await c.update(c.products.first, {'price': '700.00'}), isNull);
        expect(c.products.first.price!.display, '৳700.00');

        expect(
          await c.remove(c.products.firstWhere((p) => p.id == 'S2')),
          isNull,
        );
        expect(c.products.map((p) => p.id), ['S1']);
        expect(c.publishing.used, 1);

        // Limit reached: publishing is refused before any request.
        c.publishing = const PublishingAllowance(
          limit: 1,
          used: 1,
          remaining: 0,
        );
        api.productItems.add(productJson('S3'));
        await c.refresh();
        c.publishing = const PublishingAllowance(
          limit: 1,
          used: 1,
          remaining: 0,
        );
        final calls = api.calls.length;
        expect(
          await c.togglePublished(c.products.firstWhere((p) => p.id == 'S3')),
          contains('limit'),
        );
        expect(api.calls.length, calls);
      },
    );

    test(
      'categories: reorder saves all ids; a failed save restores the order',
      () async {
        final api = FakeApi();
        final c = WebsiteCategoriesController('W1', api: api);
        await c.load();
        expect(await c.move(2, 0), isNull);
        expect(c.categories.map((x) => x.id), ['K3', 'K1', 'K2']);
        expect(api.calls.last, 'order:K3,K1,K2');

        api.failReorder = true;
        expect(await c.move(0, 2), isNotNull);
        expect(c.categories.map((x) => x.id), ['K3', 'K1', 'K2']);
      },
    );

    test(
      'choose: adds with the public id; skips one already on the website',
      () async {
        final api = FakeApi();
        final c = ChooseProductsController('W1', api: api);
        await c.refresh();
        final lamp = c.products.single;
        expect(await c.add(lamp), isNull);
        expect(c.stateOf('lamp'), ChooseState.added);
        expect(api.calls, ['select:PUB-lamp']);
        expect(c.added, hasLength(1));

        final again = ChooseProductsController(
          'W1',
          api: FakeApi()..alreadySelected = true,
        );
        await again.refresh();
        expect(await again.add(again.products.single), isNull);
        expect(again.stateOf('lamp'), ChooseState.alreadySelected);
        expect(again.added, isEmpty);
      },
    );
  });

  for (final dark in [false, true]) {
    testWidgets(
      'detail screen renders on a small phone (${dark ? 'dark' : 'light'})',
      (tester) async {
        await pumpScreen(
          tester,
          WebsiteDetailScreen(websiteId: 'W1', api: FakeApi()),
          dark: dark,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Adil BD Mart'), findsWidgets);
        expect(find.text('Setup fee'), findsOneWidget);
        expect(find.text('Pay'), findsOneWidget);
        expect(find.text('Products'), findsOneWidget);
        expect(find.text('Website orders'), findsOneWidget);
        expect(find.text('Website settings'), findsOneWidget);
        expect(find.text('Integration'), findsOneWidget);
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -1000));
        await tester.pumpAndSettle();
        expect(find.text('Renew'), findsWidgets);
        expect(find.text('Sync now'), findsOneWidget);
      },
    );

    testWidgets(
      'products screen renders on a small phone (${dark ? 'dark' : 'light'})',
      (tester) async {
        await pumpScreen(
          tester,
          WebsiteProductsScreen(
            websiteId: 'W1',
            websiteName: 'Adil BD Mart',
            api: FakeApi(),
          ),
          dark: dark,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Unpublish'), findsOneWidget);
        expect(find.text('Publish'), findsOneWidget);
        expect(find.textContaining('1 of 200 published'), findsOneWidget);
      },
    );
  }

  test('term urgency: colour by days left, share of the term still to run', () {
    expect(TermUrgency.color(5), errorRed);
    expect(TermUrgency.color(30), warningYellow);
    expect(TermUrgency.color(200), successGreen);
    final start = DateTime(2026, 1, 1);
    final end = DateTime(2027, 1, 1); // 365 days
    expect(TermUrgency.remaining(start, end, 73), closeTo(0.2, 0.001));
    expect(TermUrgency.remaining(start, end, 999), 1.0);
    expect(TermUrgency.remaining(null, end, 10), isNull);
  });

  testWidgets('detail screen: overview figures and sections', (tester) async {
    await pumpScreen(
      tester,
      WebsiteDetailScreen(websiteId: 'W1', api: FakeApi()),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('1 charge'), findsOneWidget); // one unpaid charge
    expect(find.text('Not started'), findsOneWidget); // no hosting term yet
    for (final section in ['Manage store', 'Billing']) {
      expect(find.text(section), findsOneWidget, reason: section);
    }
    expect(find.text('Wallet balance'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -1400));
    await tester.pumpAndSettle();
    for (final section in ['Domain & hosting', 'Storefront']) {
      expect(find.text(section), findsOneWidget, reason: section);
    }
    expect(find.text('Maintenance mode'), findsOneWidget);
  });

  testWidgets('adding products (POST) re-fetches the list (GET)', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpScreen(
      tester,
      WebsiteProductsScreen(
        websiteId: 'W1',
        websiteName: 'Adil BD Mart',
        api: api,
      ),
    );
    expect(api.productsCalls, 1);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(api.calls, contains('select:PUB-lamp'));

    await tester.tap(find.textContaining('Done'));
    await tester.pumpAndSettle();
    expect(api.productsCalls, 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Publish'), findsNWidgets(2)); // S9 (new, selected) and S2

    // Let the "added" toast run out.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
