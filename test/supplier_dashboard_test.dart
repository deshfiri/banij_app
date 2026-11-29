import 'package:bbnij/feature/business/model/supplier_dashboard_model.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_dashboard/supplier_approval_card.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_dashboard/supplier_earnings_card.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_dashboard/supplier_overview_stats.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_dashboard/supplier_recent_activity_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> money(String amount, String formatted) =>
    {'amount': amount, 'currency': 'BDT', 'formatted': formatted};

/// `GET /supplier/wallet` as documented in /docs/mobile.json.
final walletJson = <String, dynamic>{
  'wallet': {
    'currency': 'BDT',
    'total': money('7000.00', '৳7,000.00'),
    'available': money('6500.00', '৳6,500.00'),
    'available_for_withdrawal': money('6000.00', '৳6,000.00'),
    'reserved': money('500.00', '৳500.00'),
    'platform_credit': money('0.00', '৳0.00'),
    'has_outstanding_recovery': false,
  },
  'payable_totals': {
    'pending': money('1200.00', '৳1,200.00'),
    'eligible': money('0.00', '৳0.00'),
    'settled': money('5000.00', '৳5,000.00'),
  },
  'recent_entries': [
    {
      'id': 'e1',
      'reference': 'LED-0001',
      'type': 'settlement_credit',
      'type_label': 'Payable settlement',
      'is_credit': true,
      'amount': money('5000.00', '৳5,000.00'),
      'description': 'Settlement for PAY-0001',
      'created_at': '2026-11-20T10:00:00Z',
    },
    {
      'id': 'e2',
      'reference': 'LED-0002',
      'type': 'withdrawal_reserved',
      'type_label': 'Withdrawal reserved',
      'is_credit': false,
      'amount': money('500.00', '৳500.00'),
      'description': 'Withdrawal WD-0001',
      'created_at': '2026-11-21T10:00:00Z',
    },
  ],
};

Future<void> pumpCard(WidgetTester tester, Widget child, {required bool dark}) async {
  tester.view.physicalSize = const Size(320, 900) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => GetMaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child)),
    ),
  ));
}

void main() {
  group('SupplierWalletModel.fromJson', () {
    test('reads balances, payable totals and entries', () {
      final wallet = SupplierWalletModel.fromJson(walletJson);
      expect(wallet.balances!.availableForWithdrawal!.display, '৳6,000.00');
      expect(wallet.payables.settled!.amount, 5000);
      expect(wallet.payables.sum, 6200);
      expect(wallet.payables.formattedSum, '৳6,200.00');
      expect(wallet.recentEntries, hasLength(2));
      expect(wallet.recentEntries.first.isCredit, isTrue);
      expect(wallet.recentEntries.first.createdAt, DateTime.utc(2026, 11, 20, 10));
    });

    test('a wallet not opened yet (null) still has payables', () {
      final wallet = SupplierWalletModel.fromJson({
        'wallet': null,
        'payable_totals': walletJson['payable_totals'],
        'recent_entries': [],
      });
      expect(wallet.balances, isNull);
      expect(wallet.payables.pending!.display, '৳1,200.00');
      expect(wallet.recentEntries, isEmpty);
    });

    test('money without formatted text falls back to the amount', () {
      expect(SupplierMoney.fromJson({'amount': '12.5'})!.display, '৳12.50');
      expect(SupplierMoney.fromJson(null), isNull);
    });
  });

  test('SupplierStockSummary sums approved quantities and pending updates', () {
    final stock = SupplierStockSummary.fromJson({
      'data': [
        {'id': 'o1', 'available_quantity': 120, 'pending_update': false},
        {'id': 'o2', 'available_quantity': 30, 'pending_update': true},
        {'id': 'o3', 'available_quantity': 0, 'pending_update': true},
      ],
    });
    expect(stock.units, 150);
    expect(stock.offers, 3);
    expect(stock.pendingUpdates, 2);
    expect(SupplierStockSummary.fromJson({}).units, 0);
  });

  group('SupplierApprovalState.of', () {
    test('maps each API status to its step and action', () {
      expect(SupplierApprovalState.of('kyc_pending').activeStep, 1);
      expect(SupplierApprovalState.of('kyc_pending').action, SupplierApprovalAction.openApplication);
      expect(SupplierApprovalState.of('correction_required').actionLabelKey, 'supplier_update_documents');
      expect(SupplierApprovalState.of('under_review').activeStep, 2);
      expect(SupplierApprovalState.of('under_review').action, SupplierApprovalAction.viewHistory);
      expect(SupplierApprovalState.of('approved').isComplete, isTrue);
      expect(SupplierApprovalState.of('verification_pending').action, SupplierApprovalAction.none);
    });

    test('blocked statuses are danger', () {
      for (final status in ['rejected', 'suspended', 'closed']) {
        expect(SupplierApprovalState.of(status).tone, 'danger', reason: status);
      }
    });

    test('draft and unknown statuses ask to finish the application', () {
      expect(SupplierApprovalState.of('draft').titleKey, 'supplier_status_draft_title');
      expect(SupplierApprovalState.of('something_new').titleKey, 'supplier_status_draft_title');
      expect(SupplierApprovalState.of(null).action, SupplierApprovalAction.openApplication);
    });
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('approval card renders on a small phone ($mode)', (tester) async {
      var opened = 0;
      await pumpCard(
        tester,
        SupplierApprovalCard(
          state: SupplierApprovalState.of('kyc_pending'),
          statusLabel: 'KYC pending',
          onOpenApplication: () => opened++,
          onViewHistory: () {},
        ),
        dark: dark,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('KYC pending'), findsOneWidget);
      await tester.tap(find.text('open_application'.tr));
      expect(opened, 1);
    });

    testWidgets('approved card has no action button ($mode)', (tester) async {
      await pumpCard(
        tester,
        SupplierApprovalCard(
          state: SupplierApprovalState.of('approved'),
          statusLabel: 'Approved',
          onOpenApplication: () {},
          onViewHistory: () {},
        ),
        dark: dark,
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
    });

    testWidgets('earnings, stats and activity render on a small phone ($mode)', (tester) async {
      final wallet = SupplierWalletModel.fromJson(walletJson);
      await pumpCard(
        tester,
        Column(children: [
          const SupplierOverviewStats(
            counts: SupplierActivityCounts(
              activeListings: 1234567,
              listingsInReview: 3,
              offers: 12,
            ),
          ),
          SupplierEarningsCard(wallet: wallet, onRetry: () {}),
          SupplierRecentActivityCard(entries: wallet.recentEntries),
        ]),
        dark: dark,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('৳1,200.00'), findsOneWidget);
      expect(find.text('৳5,000.00'), findsOneWidget);
      expect(find.text('+৳5,000.00'), findsOneWidget);
      expect(find.text('−৳500.00'), findsOneWidget);
      expect(find.text('1,234,567'), findsOneWidget);
      expect(find.text('৳6,200.00'), findsOneWidget); // payables total
      expect(find.text('—'), findsOneWidget); // stock not loaded
    });

    testWidgets('failed wallet shows a retry; no entries shows the empty state ($mode)', (tester) async {
      var retries = 0;
      await pumpCard(
        tester,
        Column(children: [
          SupplierEarningsCard(wallet: null, onRetry: () => retries++),
          const SupplierRecentActivityCard(entries: []),
        ]),
        dark: dark,
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.receipt_long_rounded), findsOneWidget);
      await tester.tap(find.byType(TextButton));
      expect(retries, 1);
    });
  }
}
