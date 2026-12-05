import 'package:bbnij/feature/business/data/supplier_endpoints.dart';
import 'package:bbnij/feature/business/model/supplier_allocation_model.dart';
import 'package:bbnij/feature/business/presentation/controllers/supplier_allocations_controller.dart';
import 'package:bbnij/feature/business/presentation/supplier_allocations_screen.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_allocations/supplier_allocation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount, String formatted) => {
  'amount': amount,
  'currency': 'BDT',
  'formatted': formatted,
};

Map<String, dynamic> allocation(String id, {String status = 'shipped', bool withPayable = true}) => {
  'id': id,
  'order_reference': 'ORD-$id',
  'order_status': status,
  'placed_at': '2026-12-03T10:00:00Z',
  'product_name': 'Cotton Shirt $id',
  'variant': '01JVARIANT',
  'quantity': 2,
  'supplier_rate': money('180.00', '৳180.00'),
  'allocated_at': '2026-12-03T11:00:00Z',
  'payable': withPayable
      ? {
          'id': 'pay-$id',
          'reference': 'PAY-$id',
          'status': 'pending',
          'status_label': 'Pending',
          'status_tone': 'info',
          'gross_amount': money('360.00', '৳360.00'),
          'net_amount': money('342.00', '৳342.00'),
          'delivered_at': null,
          'payment_settled_at': null,
          'eligible_at': null,
        }
      : null,
};

/// `GET /supplier/allocations` as documented.
Map<String, dynamic> pageJson(List<Map<String, dynamic>> rows, {int page = 1, int lastPage = 1, int? total}) => {
  'data': rows,
  'links': {'first': '?page=1', 'last': '?page=$lastPage', 'prev': null, 'next': page < lastPage ? '?page=${page + 1}' : null},
  'meta': {'current_page': page, 'from': 1, 'last_page': lastPage, 'per_page': 20, 'to': rows.length, 'total': total ?? rows.length},
};

class _FakeAllocationsController extends SupplierAllocationsController {
  final Map<int, Map<String, dynamic>> pages;
  final bool fail;
  final requested = <int>[];

  _FakeAllocationsController(this.pages, {this.fail = false});

  @override
  Future<SupplierAllocationPageModel> fetchPage(int page) async {
    requested.add(page);
    if (fail) throw Exception('Supplier account not approved');
    return SupplierAllocationPageModel.fromJson(pages[page]!);
  }
}

Future<void> pumpScreen(WidgetTester tester, SupplierAllocationsController controller, {bool dark = false}) async {
  tester.view.physicalSize = const Size(320, 1400) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: SupplierAllocationsScreen(controller: controller),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test('allocations endpoint pages with ?page=', () {
    expect(SupplierEndPoints.allocations(), '/supplier/allocations');
    expect(SupplierEndPoints.allocations(page: 2), '/supplier/allocations?page=2');
  });

  group('SupplierAllocationPageModel.fromJson', () {
    test('reads lines, rates, payables and paging', () {
      final page = SupplierAllocationPageModel.fromJson(pageJson([allocation('1')], lastPage: 3, total: 41));
      final line = page.items.single;
      expect(line.orderReference, 'ORD-1');
      expect(line.orderStatus, 'shipped');
      expect(line.quantity, 2);
      expect(line.supplierRate!.display, '৳180.00');
      expect(line.date, DateTime.utc(2026, 12, 3, 10));
      expect(line.payable!.reference, 'PAY-1');
      expect(line.payable!.netAmount!.display, '৳342.00');
      expect(page.total, 41);
      expect(page.hasMore, isTrue);
    });

    test('a line without payable or rate, and the last page', () {
      final page = SupplierAllocationPageModel.fromJson(
        pageJson([
          {...allocation('2', withPayable: false), 'supplier_rate': null, 'quantity': null},
        ]),
      );
      expect(page.items.single.payable, isNull);
      expect(page.items.single.supplierRate, isNull);
      expect(page.items.single.quantity, isNull);
      expect(page.hasMore, isFalse);
    });
  });

  test('order status tone and readable label', () {
    expect(supplierOrderStatusTone('delivered'), 'success');
    expect(supplierOrderStatusTone('in_transit'), 'info');
    expect(supplierOrderStatusTone('payment_pending'), 'warning');
    expect(supplierOrderStatusTone('cancelled'), 'danger');
    expect(supplierOrderStatusTone('refunded'), 'neutral');
    // No translations loaded here: the raw value made readable.
    expect(supplierOrderStatusLabel('ready_for_fulfillment'), 'Ready for fulfillment');
  });

  for (final dark in [false, true]) {
    testWidgets('lists allocated lines with status, figures and payable (${dark ? 'dark' : 'light'})', (tester) async {
      final controller = _FakeAllocationsController({
        1: pageJson([
          allocation('1'),
          allocation('2', status: 'customer_verification_pending', withPayable: false),
        ], total: 2),
      });
      addTearDown(controller.dispose);
      await controller.refresh();
      await pumpScreen(tester, controller, dark: dark);

      expect(tester.takeException(), isNull);
      expect(find.text('Cotton Shirt 1'), findsOneWidget);
      expect(find.text('ORD-1 · 3 Dec 2026'), findsOneWidget);
      expect(find.text('Shipped'), findsOneWidget);
      expect(find.text('Customer verification pending'), findsOneWidget);
      expect(find.text('৳180.00'), findsNWidgets(2));
      expect(find.text('৳342.00'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('supplier_allocation_no_payable'.tr), findsOneWidget);
      // Only the line with a payable opens it.
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    });
  }

  testWidgets('load more appends the next page', (tester) async {
    final controller = _FakeAllocationsController({
      1: pageJson([allocation('1')], lastPage: 2, total: 2),
      2: pageJson([allocation('2')], page: 2, lastPage: 2, total: 2),
    });
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    await tester.tap(find.text('supplier_payables_load_more'.tr));
    await tester.pump();
    expect(controller.requested, [1, 2]);
    expect(find.text('Cotton Shirt 2'), findsOneWidget);
    expect(find.text('supplier_payables_load_more'.tr), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty and failed states', (tester) async {
    final empty = _FakeAllocationsController({1: pageJson([])});
    addTearDown(empty.dispose);
    await empty.refresh();
    await pumpScreen(tester, empty);
    expect(find.text('supplier_allocations_empty'.tr), findsOneWidget);

    final failed = _FakeAllocationsController({}, fail: true);
    addTearDown(failed.dispose);
    await failed.refresh();
    await pumpScreen(tester, failed);
    expect(find.text('supplier_allocations_load_error'.tr), findsOneWidget);
    expect(find.text('Supplier account not approved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
