import 'package:bbnij/feature/partner_website/data/partner_website_api.dart';
import 'package:bbnij/feature/partner_website/model/website_order_models.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_order_detail_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_orders_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/website_order_detail_screen.dart';
import 'package:bbnij/feature/partner_website/presentation/website_orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount) => {'amount': amount, 'currency': 'BDT', 'formatted': '৳$amount'};

Map<String, dynamic> orderRow(String id, {String status = 'new', String tone = 'info', String? payment = 'awaiting'}) => {
  'id': id,
  'reference': 'WO-$id',
  'storefront_reference': 'S-$id',
  'customer': 'Rahima Khatun',
  'status': status,
  'status_label': status == 'cancelled' ? 'Cancelled' : 'New',
  'status_tone': tone,
  'payment_state': payment,
  'payment_method': 'cod',
  'total': money('1250.00'),
  'placed_at': '2026-11-30T10:15:00+06:00',
};

Map<String, dynamic> listJson({int page = 1, int lastPage = 2}) => {
  'data': [orderRow('A${page}1'), orderRow('A${page}2', status: 'delivered', tone: 'success', payment: 'paid')],
  'links': {},
  'meta': {'current_page': page, 'last_page': lastPage, 'total': 3},
  'website': {'id': 'W1', 'name': 'Nasrin Fashion'},
  'filters': {'search': null, 'status': null},
  'statuses': [
    {'value': 'new', 'label': 'New'},
    {'value': 'delivered', 'label': 'Delivered'},
  ],
};

Map<String, dynamic> detailJson({bool cancelled = false, bool withReturn = false}) => {
  'data': {
    ...orderRow('A11', status: cancelled ? 'cancelled' : 'delivered', tone: cancelled ? 'danger' : 'success', payment: 'paid'),
    'customer_details': {'name': 'Rahima Khatun', 'mobile': '01711000000', 'email': null, 'is_guest': true},
    'shipping_address': {'name': 'Rahima', 'line1': 'House 12, Road 5', 'area': 'Dhanmondi', 'city': 'Dhaka'},
    'billing_address': null,
    'customer_note': 'Please call before delivery',
    'paid_at': '2026-11-30T12:00:00+06:00',
    'cancelled_at': cancelled ? '2026-11-30T13:00:00+06:00' : null,
    'tracks': {
      'fulfillment': {'label': 'Packed', 'tone': 'success'},
      'delivery': {'label': 'Delivered', 'tone': 'success'},
      'courier': {'label': 'Steadfast', 'tone': 'info'},
    },
    'shipments': [
      {
        'reference': 'P-1',
        'courier': 'Steadfast',
        'tracking_number': 'SF123456',
        'status_label': 'Delivered',
        'status_tone': 'success',
        'events': [
          {'code': 'picked_up', 'description': null, 'at': '2026-11-30T14:00:00+06:00'},
          {'code': 'delivered', 'description': 'Delivered to customer', 'at': '2026-12-01T11:00:00+06:00'},
        ],
      },
    ],
    'totals': {
      'subtotal': money('1150.00'),
      'discount': money('0.00'),
      'delivery': money('100.00'),
      'tax': money('0.00'),
      'total': money('1250.00'),
    },
    'lines': [
      {
        'id': 'L1',
        'name': 'Jamdani Saree',
        'sku': 'SKU-1',
        'variant': 'Red',
        'quantity': 2,
        'unit_price': money('575.00'),
        'total': money('1150.00'),
        'reservation': {'status': 'committed', 'status_label': 'inventory.reservation_statuses.committed', 'expires_at': '2026-12-02T00:00:00+06:00'},
      },
    ],
    'payment': {'state': 'paid', 'method': 'cod', 'expires_at': null, 'completed_at': '2026-11-30T12:00:00+06:00'},
    'timeline': [
      {'status': 'new', 'status_label': 'Order placed', 'at': '2026-11-30T10:15:00+06:00', 'note': ''},
    ],
  },
  'confirmation': {'status': 'verified', 'status_label': 'Confirmed by SMS', 'confirmed_at': '2026-11-30T10:20:00+06:00'},
  'history': [
    {'new_status': 'delivered', 'new_status_label': 'Delivered', 'changed_at': '2026-12-01T11:00:00+06:00', 'note': 'Courier update'},
  ],
  'returnable': {
    'eligible': !cancelled,
    'refusal': cancelled ? {'code': 'cancelled', 'message': 'A cancelled order cannot be returned.'} : null,
    'window_closes_at': '2026-12-08T23:59:59+06:00',
    'lines': [
      {'sku': 'SKU-1', 'name': 'Jamdani Saree', 'quantity': 2, 'returnable': 2},
    ],
  },
  'returns': [
    if (withReturn)
      {
        'id': 'R1',
        'reference': 'RT-1',
        'status': 'requested',
        'status_label': 'Requested',
        'reason': 'damaged',
        'lines': {'SKU-1': 1},
        'can_cancel': true,
      },
  ],
  'reasons': ['damaged', 'wrong_item', 'changed_mind', 'other'],
  'can': {'cancel': false, 'request_return': !cancelled},
};

class FakeOrdersApi implements PartnerWebsiteApi {
  final List<String> calls = [];
  final List<ReturnRequestInput> returnInputs = [];
  bool empty = false;
  bool failReturnOnce = false;
  bool returned = false;
  bool unpaid = false;

  @override
  Future<WebsiteOrdersPage> orders(String website, {String? search, String? status, int page = 1}) async {
    calls.add('orders:${status ?? ''}:${search ?? ''}:$page');
    if (empty) return WebsiteOrdersPage.fromJson({...listJson(), 'data': [], 'meta': {'total': 0}});
    return WebsiteOrdersPage.fromJson(listJson(page: page));
  }

  @override
  Future<WebsiteOrderDetail> order(String website, String order) async {
    calls.add('order');
    final json = detailJson(withReturn: returned);
    if (unpaid) {
      (json['data'] as Map)['payment_state'] = 'awaiting';
      json['can'] = {'cancel': true, 'request_return': false};
    }
    return WebsiteOrderDetail.fromJson(json);
  }

  @override
  Future<WebsiteOrderDetail> cancelOrder(String website, String order) async {
    calls.add('cancel');
    return WebsiteOrderDetail.fromJson(detailJson(cancelled: true));
  }

  @override
  Future<void> requestReturn(String website, String order, ReturnRequestInput input) async {
    calls.add('return');
    returnInputs.add(input);
    if (failReturnOnce) {
      failReturnOnce = false;
      throw const PartnerWebsiteException('Could not reach the server.');
    }
    returned = true;
  }

  @override
  Future<WebsiteOrderDetail> cancelReturn(String website, String order, String ret) async {
    calls.add('cancelReturn:$ret');
    returned = false;
    return WebsiteOrderDetail.fromJson(detailJson());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pump(WidgetTester tester, Widget screen, {bool dark = false, double height = 3200}) async {
  tester.view.physicalSize = Size(320, height) * 2;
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

Future<void> settleToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  group('Parsing', () {
    test('order list: rows, paging, statuses and website name', () {
      final page = WebsiteOrdersPage.fromJson(listJson());
      expect(page.orders, hasLength(2));
      expect(page.orders.first.reference, 'WO-A11');
      expect(page.orders.first.isCod, isTrue);
      expect(page.orders.first.total!.display, '৳1250.00');
      expect(page.hasMore, isTrue);
      expect(page.total, 3);
      expect(page.statuses.map((s) => s.value), ['new', 'delivered']);
      expect(page.websiteName, 'Nasrin Fashion');
    });

    test('order detail: customer, address, tracks, parcels, totals, returns, activity', () {
      final d = WebsiteOrderDetail.fromJson(detailJson(withReturn: true));
      expect(d.customer.mobile, '01711000000');
      expect(d.customer.isGuest, isTrue);
      expect(d.shippingAddress!.text, 'House 12, Road 5, Dhanmondi, Dhaka');
      expect(d.billingAddress, isNull);
      expect(d.fulfillment!.label, 'Packed');
      expect(d.courier!.tone, 'info');
      expect(d.shipments.single.trackingNumber, 'SF123456');
      expect(d.shipments.single.events.first.label, 'Delivered to customer'); // newest first
      expect(d.shipments.single.events.last.label, 'Picked up'); // code humanised
      expect(OrderTotals.shows(d.totals.discount), isFalse); // zero discount hidden
      expect(OrderTotals.shows(d.totals.delivery), isTrue);
      expect(d.lines.single.reservationStatus, 'committed');
      expect(d.confirmation!.label, 'Confirmed by SMS');
      expect(d.returnable.eligible, isTrue);
      expect(d.returnable.returnableLines.single.max, 2);
      expect(d.returns.single.lines, ['1 × SKU-1']);
      expect(d.returns.single.canCancel, isTrue);
      expect(d.reasons, ['damaged', 'wrong_item', 'changed_mind', 'other']);
      expect(d.canRequestReturn, isTrue);
      expect(d.canCancel, isFalse);
      // Timeline and history together, newest first.
      expect(d.activity.map((e) => e.label), ['Delivered', 'Order placed']);
    });

    test('a refusal object becomes its message', () {
      final d = WebsiteOrderDetail.fromJson(detailJson(cancelled: true));
      expect(d.returnable.eligible, isFalse);
      expect(d.returnable.refusal, 'A cancelled order cannot be returned.');
    });

    test('return body: chosen lines only, empty note as null, the key kept', () {
      const input = ReturnRequestInput(
        reason: 'damaged',
        lines: {'SKU-1': 1, 'SKU-2': 0},
        note: '  ',
        idempotencyKey: 'key-1',
      );
      expect(input.isComplete, isTrue);
      expect(input.toJson(), {
        'reason': 'damaged',
        'lines': {'SKU-1': 1},
        'note': null,
        'idempotency_key': 'key-1',
      });
      expect(const ReturnRequestInput(reason: 'damaged', lines: {'SKU-1': 0}, idempotencyKey: 'k').isComplete, isFalse);
    });
  });

  group('Controllers', () {
    test('list: filters, next page and replacing a row', () async {
      final api = FakeOrdersApi();
      final c = WebsiteOrdersController('W1', api: api);
      await c.refresh();
      expect(c.orders, hasLength(2));
      expect(c.websiteName, 'Nasrin Fashion');

      await c.loadMore();
      expect(c.orders, hasLength(4));
      expect(api.calls.last, 'orders:::2');

      c.setStatus('delivered');
      await Future<void>.delayed(Duration.zero);
      expect(api.calls.last, 'orders:delivered::1');
      expect(c.isFiltered, isTrue);

      c.replace(WebsiteOrderSummary.fromJson(orderRow('A11', status: 'cancelled', tone: 'danger')));
      expect(c.orders.first.statusLabel, 'Cancelled');
      c.dispose();
    });

    test('detail: cancel shows the returned order and tells the list', () async {
      final changed = <WebsiteOrderSummary>[];
      final c = WebsiteOrderDetailController('W1', 'A11', api: FakeOrdersApi()..unpaid = true, onChanged: changed.add);
      await c.load();
      expect(c.order!.canCancel, isTrue);
      expect(await c.cancel(), isNull);
      expect(c.order!.summary.status, 'cancelled');
      expect(changed.single.status, 'cancelled');
      c.dispose();
    });

    test('return: a retry reuses the key; the next return gets a new one', () async {
      var n = 0;
      final api = FakeOrdersApi()..failReturnOnce = true;
      final c = WebsiteOrderDetailController('W1', 'A11', api: api, newKey: () => 'key-${++n}');
      await c.load();

      ReturnRequestInput input() =>
          ReturnRequestInput(reason: 'damaged', lines: const {'SKU-1': 1}, idempotencyKey: c.returnKey);

      expect(await c.requestReturn(input()), isNotNull); // dropped connection
      expect(await c.requestReturn(input()), isNull); // retry
      expect(api.returnInputs.map((i) => i.idempotencyKey), ['key-1', 'key-1']);
      expect(c.order!.returns.single.reference, 'RT-1'); // reloaded after the return
      expect(c.returnKey, 'key-2');

      expect(await c.cancelReturn(c.order!.returns.single), isNull);
      expect(c.order!.returns, isEmpty);
      c.dispose();
    });
  });

  group('Screens', () {
    for (final dark in [false, true]) {
      testWidgets('order list renders on a small phone (${dark ? 'dark' : 'light'})', (tester) async {
        await pump(tester, WebsiteOrdersScreen(websiteId: 'W1', api: FakeOrdersApi()), dark: dark, height: 1400);
        expect(tester.takeException(), isNull);
        expect(find.text('Website orders'), findsOneWidget);
        expect(find.text('#WO-A11'), findsOneWidget);
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Delivered'), findsWidgets); // filter chip and status
        expect(find.textContaining('Nasrin Fashion · 3 orders'), findsOneWidget);
      });

      testWidgets('order detail renders every section (${dark ? 'dark' : 'light'})', (tester) async {
        await pump(
          tester,
          WebsiteOrderDetailScreen(websiteId: 'W1', orderId: 'A11', api: FakeOrdersApi()..returned = true),
          dark: dark,
        );
        expect(tester.takeException(), isNull);
        for (final text in ['Items (1)', 'Customer', 'Parcels & tracking', 'Returns']) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        await tester.scrollUntilVisible(
          find.text('Activity'),
          300,
          scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
        );
        expect(find.text('Activity'), findsOneWidget);
        expect(find.text('SF123456'), findsOneWidget);
        expect(find.text('Jamdani Saree'), findsOneWidget);
        expect(find.text('Please call before delivery'), findsOneWidget);
        expect(find.text('Withdraw'), findsOneWidget);
        expect(find.text('Request return'), findsOneWidget);
        expect(find.text('Cancel order'), findsNothing); // can.cancel is false
        expect(find.text('Discount'), findsNothing); // zero
      });
    }

    testWidgets('empty list explains where orders come from', (tester) async {
      await pump(tester, WebsiteOrdersScreen(websiteId: 'W1', api: FakeOrdersApi()..empty = true), height: 1400);
      expect(find.text('No orders yet'), findsOneWidget);
    });

    testWidgets('tapping an order opens its detail', (tester) async {
      await pump(tester, WebsiteOrdersScreen(websiteId: 'W1', api: FakeOrdersApi()), height: 1400);
      await tester.tap(find.text('#WO-A11'));
      await tester.pumpAndSettle();
      expect(find.text('Customer'), findsOneWidget);
    });

    testWidgets('requesting a return sends the reason and the chosen lines', (tester) async {
      final api = FakeOrdersApi();
      await pump(tester, WebsiteOrderDetailScreen(websiteId: 'W1', orderId: 'A11', api: api));
      await tester.tap(find.text('Request return'));
      await tester.pumpAndSettle();
      expect(find.text('Request a return'), findsOneWidget);

      await tester.tap(find.text('Damaged'));
      await tester.pump();
      // The only returnable line starts at its full quantity; take one off.
      await tester.tap(find.byIcon(Icons.remove_rounded).last);
      await tester.pump();
      await tester.tap(find.text('Send return request'));
      await tester.pumpAndSettle();

      expect(api.returnInputs.single.reason, 'damaged');
      expect(api.returnInputs.single.chosen, {'SKU-1': 1});
      expect(find.text('Request a return'), findsNothing); // sheet closed
      expect(find.text('Returns'), findsOneWidget);
      await settleToasts(tester);
    });

    testWidgets('an unpaid order offers Cancel order', (tester) async {
      final api = FakeOrdersApi()..unpaid = true;
      await pump(tester, WebsiteOrderDetailScreen(websiteId: 'W1', orderId: 'A11', api: api));
      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Cancel order')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('cancel'));
      expect(find.text('Cancelled'), findsWidgets);
      await settleToasts(tester);
    });
  });
}
