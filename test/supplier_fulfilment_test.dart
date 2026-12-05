import 'package:bbnij/constants/app_translations.dart';
import 'package:bbnij/feature/business/data/supplier_endpoints.dart';
import 'package:bbnij/feature/business/model/supplier_fulfilment_model.dart';
import 'package:bbnij/feature/business/presentation/controllers/supplier_fulfilment_controller.dart';
import 'package:bbnij/feature/business/presentation/supplier_fulfilment_screen.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_fulfilment/supplier_fulfilment_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> commitment(
  String id, {
  String status = 'awaiting_confirmation',
  String label = 'Awaiting confirmation',
  String tone = 'warning',
  bool terminal = false,
  List<String> actions = const ['confirm', 'decline'],
  bool needsDate = false,
  String? cancelledReason,
}) => {
  'id': id,
  'reference': 'FUL-$id',
  'status': status,
  'status_label': label,
  'status_tone': tone,
  'is_terminal': terminal,
  'product_name': 'Cotton Shirt $id',
  'sku': 'CS-BLU-M',
  'quantity': 12,
  'supply_mode': 'ready_stock',
  'supply_mode_label': 'Ready stock',
  'lead_time_days': 3,
  'due_at': '2099-12-10T10:00:00Z',
  'confirmation_due_at': '2099-12-05T10:00:00Z',
  'needs_expected_ready_at': needsDate,
  'expected_ready_at': null,
  'failed_reason': null,
  'cancelled_reason': cancelledReason,
  'available_actions': actions,
};

/// `GET /supplier/fulfilment` as documented.
Map<String, dynamic> pageJson(List<Map<String, dynamic>> rows, {int total = 0}) => {
  'data': rows,
  'links': {'first': '?page=1', 'last': '?page=1', 'prev': null, 'next': null},
  'meta': {'current_page': 1, 'from': 1, 'last_page': 1, 'per_page': 20, 'to': rows.length, 'total': total},
};

class _FakeFulfilmentController extends SupplierFulfilmentController {
  final List<Map<String, dynamic>> rows;
  final Object? refuseWith;
  final sent = <({String id, String action, String? reason, DateTime? expectedReadyAt})>[];

  _FakeFulfilmentController(this.rows, {this.refuseWith});

  @override
  Future<SupplierFulfilmentPageModel> fetchPage(int page) async =>
      SupplierFulfilmentPageModel.fromJson(pageJson(rows, total: rows.length));

  @override
  Future<SupplierFulfilmentModel> sendAdvance(
    String commitmentId,
    String action, {
    String? reason,
    DateTime? expectedReadyAt,
  }) async {
    sent.add((id: commitmentId, action: action, reason: reason, expectedReadyAt: expectedReadyAt));
    final refusal = refuseWith;
    if (refusal != null) throw refusal;
    final next = switch (action) {
      'mark_ready' => commitment(commitmentId, status: 'ready', label: 'Ready', tone: 'success', actions: const []),
      'decline' => commitment(commitmentId,
          status: 'cancelled', label: 'Cancelled', tone: 'neutral', terminal: true, actions: const [], cancelledReason: reason),
      _ => commitment(commitmentId, status: 'confirmed', label: 'Confirmed', tone: 'info', actions: const ['start_preparing']),
    };
    return SupplierFulfilmentModel.fromJson(next);
  }
}

Future<void> pumpScreen(WidgetTester tester, SupplierFulfilmentController controller, {bool dark = false}) async {
  tester.view.physicalSize = const Size(320, 1600) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: SupplierFulfilmentScreen(controller: controller),
      ),
    ),
  );
  await tester.pump();
}

/// Lets the toast that follows a move appear and go.
Future<void> settleToast(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Finder inDialog(Finder finder) => find.descendant(of: find.byType(AlertDialog), matching: finder);

void main() {
  test('fulfilment endpoints', () {
    expect(SupplierEndPoints.fulfilment(), '/supplier/fulfilment');
    expect(SupplierEndPoints.fulfilment(page: 3), '/supplier/fulfilment?page=3');
    expect(SupplierEndPoints.advanceFulfilment('01J ABC'), '/supplier/fulfilment/01J%20ABC/advance');
  });

  test('SupplierFulfilmentPageModel.fromJson reads every field', () {
    final page = SupplierFulfilmentPageModel.fromJson(pageJson([commitment('1', needsDate: true)], total: 7));
    final item = page.items.single;
    expect(item.reference, 'FUL-1');
    expect(item.isAwaitingConfirmation, isTrue);
    expect(item.quantity, 12);
    expect(item.supplyModeLabel, 'Ready stock');
    expect(item.leadTimeDays, 3);
    expect(item.due, DateTime.utc(2099, 12, 10, 10));
    expect(item.needsExpectedReadyAt, isTrue);
    expect(item.expectedReady, isNull);
    expect(item.availableActions, ['confirm', 'decline']);
    expect(page.total, 7);
    expect(page.hasMore, isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets('commitments with status, figures, deadline and actions (${dark ? 'dark' : 'light'})', (tester) async {
      final controller = _FakeFulfilmentController([
        commitment('1'),
        commitment('2', status: 'cancelled', label: 'Cancelled', tone: 'neutral', terminal: true, actions: const [], cancelledReason: 'Out of stock'),
      ]);
      addTearDown(controller.dispose);
      await controller.refresh();
      await pumpScreen(tester, controller, dark: dark);

      expect(tester.takeException(), isNull);
      expect(find.text('Cotton Shirt 1'), findsOneWidget);
      expect(find.text('Awaiting confirmation'), findsOneWidget);
      expect(find.text('Ready stock'), findsNWidgets(2));
      expect(find.text('12'), findsNWidgets(2));
      expect(find.textContaining('Confirm by'), findsOneWidget); // deadline still ahead
      expect(find.text('Cancelled: Out of stock'), findsOneWidget);
      // Only the open commitment has buttons; the cancelled one shows why.
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);
      expect(find.byType(SupplierFulfilmentCard), findsNWidgets(2));
    });
  }

  testWidgets('mark ready asks first, then shows the updated commitment', (tester) async {
    final controller = _FakeFulfilmentController([
      commitment('1', status: 'preparing', label: 'Preparing', tone: 'info', actions: const ['mark_ready']),
    ]);
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    await tester.tap(find.text('Mark ready'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(inDialog(find.text('Mark ready')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // dialog closed

    expect(controller.sent.single.action, 'mark_ready');
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Mark ready'), findsNothing);
    await settleToast(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decline needs a reason and sends it', (tester) async {
    final controller = _FakeFulfilmentController([commitment('1')]);
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    // Without a reason the dialog stays open with an error.
    await tester.tap(inDialog(find.text('supplier_fulfilment_action_decline'.tr)));
    await tester.pump();
    expect(find.text('supplier_fulfilment_decline_required'.tr), findsOneWidget);
    expect(controller.sent, isEmpty);

    await tester.enterText(inDialog(find.byType(TextField)), '  Supplier out of stock  ');
    await tester.tap(inDialog(find.text('supplier_fulfilment_action_decline'.tr)));
    await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 2));

    expect(controller.sent.single.action, 'decline');
    expect(controller.sent.single.reason, 'Supplier out of stock');
    expect(find.text('Cancelled'), findsOneWidget);
    await settleToast(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refused move keeps the commitment and shows the reason', (tester) async {
    final controller = _FakeFulfilmentController(
      [commitment('1', actions: const ['confirm'])],
      refuseWith: Exception('This commitment can no longer be confirmed.'),
    );
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('Confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(controller.sent.single.action, 'confirm');
    expect(find.text('This commitment can no longer be confirmed.'), findsOneWidget);
    expect(find.text('Awaiting confirmation'), findsOneWidget);
    expect(controller.busyIds, isEmpty);
    await settleToast(tester);
  });

  testWidgets('confirm asks for the ready date when the commitment needs one', (tester) async {
    final controller = _FakeFulfilmentController([commitment('1', needsDate: true, actions: const ['confirm'])]);
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    // Cancelling the picker sends nothing.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(controller.sent, isEmpty);
  });
}
