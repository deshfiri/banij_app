import 'package:bbnij/feature/business/model/supplier_dashboard_model.dart';
import 'package:bbnij/feature/business/model/supplier_payable_model.dart';
import 'package:bbnij/feature/business/presentation/controllers/supplier_payables_controller.dart';
import 'package:bbnij/feature/business/presentation/supplier_payables_screen.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_payables/supplier_payable_total_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount, String formatted) => {
  'amount': amount,
  'currency': 'BDT',
  'formatted': formatted,
};

final _rows = [
  {
    'id': 'p1',
    'reference': 'PAY-001',
    'product_name': 'Cotton Shirt',
    'quantity': 2,
    'net_amount': money('180.00', '৳180.00'),
    'status': 'eligible',
    'status_label': 'Eligible',
    'status_tone': 'success',
  },
  {
    'id': 'p2',
    'reference': 'PAY-002',
    'product_name': 'Denim Jacket',
    'quantity': 1,
    'net_amount': money('450.00', '৳450.00'),
    'status': 'pending',
    'status_label': 'Pending',
    'status_tone': 'warning',
  },
];

/// Serves fixed payables and totals instead of calling the API, and
/// records the status of every page request.
class _FakePayablesController extends SupplierPayablesController {
  final bool totalsFail;
  final requests = <String?>[];

  _FakePayablesController({this.totalsFail = false});

  @override
  Future<SupplierPayablesPageModel> fetchPage({String? status, required int page}) async {
    requests.add(status);
    return SupplierPayablesPageModel.fromJson({
      'data': status == null ? _rows : _rows.where((row) => row['status'] == status).toList(),
      'meta': {'current_page': 1, 'last_page': 1},
    });
  }

  @override
  Future<SupplierPayableTotals> fetchTotals() async {
    if (totalsFail) throw Exception('offline');
    return SupplierPayableTotals.fromJson({
      'pending': money('1200.00', '৳1,200.00'),
      'eligible': money('2800.00', '৳2,800.00'),
      'settled': money('5000.00', '৳5,000.00'),
    });
  }
}

Future<void> pumpScreen(WidgetTester tester, SupplierPayablesController controller, {bool dark = false}) async {
  tester.view.physicalSize = const Size(320, 900) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: SupplierPayablesScreen(controller: controller),
      ),
    ),
  );
  await tester.pump();
}

Finder cardLabel(String key) =>
    find.descendant(of: find.byType(SupplierPayableTotalCards), matching: find.text(key.tr));

void main() {
  for (final dark in [false, true]) {
    testWidgets('shows the three stage totals and the payables (${dark ? 'dark' : 'light'})', (tester) async {
      final controller = _FakePayablesController();
      addTearDown(controller.dispose);
      await controller.refresh();
      await pumpScreen(tester, controller, dark: dark);

      expect(tester.takeException(), isNull);
      expect(find.text('৳1,200.00'), findsOneWidget);
      expect(find.text('৳2,800.00'), findsOneWidget);
      expect(find.text('৳5,000.00'), findsOneWidget);
      expect(find.text('Cotton Shirt'), findsOneWidget);
      expect(find.text('Denim Jacket'), findsOneWidget);
      expect(find.byType(SupplierPayableFilterPill), findsNothing);
    });
  }

  testWidgets('tapping a total card filters the list; tapping again shows all', (tester) async {
    final controller = _FakePayablesController();
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    await tester.tap(cardLabel('supplier_payable_eligible'));
    await tester.pump();
    expect(controller.requests.last, 'eligible');
    expect(find.text('Cotton Shirt'), findsOneWidget);
    expect(find.text('Denim Jacket'), findsNothing);
    expect(find.byType(SupplierPayableFilterPill), findsOneWidget);

    // The pill's close button shows all again.
    await tester.tap(find.byType(SupplierPayableFilterPill));
    await tester.pump();
    expect(controller.requests.last, isNull);
    expect(controller.selectedStatus, '');
    expect(find.text('Denim Jacket'), findsOneWidget);

    // Tapping the selected card again also shows all.
    await tester.tap(cardLabel('supplier_payable_pending'));
    await tester.pump();
    expect(controller.selectedStatus, 'pending');
    expect(find.text('Cotton Shirt'), findsNothing);
    await tester.tap(cardLabel('supplier_payable_pending'));
    await tester.pump();
    expect(controller.selectedStatus, '');
    expect(find.text('Cotton Shirt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed totals show a dash; the list still loads', (tester) async {
    final controller = _FakePayablesController(totalsFail: true);
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    expect(tester.takeException(), isNull);
    expect(find.descendant(of: find.byType(SupplierPayableTotalCards), matching: find.text('—')), findsNWidgets(3));
    expect(find.text('Cotton Shirt'), findsOneWidget);
  });
}
