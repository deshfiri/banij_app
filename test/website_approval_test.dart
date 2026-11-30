import 'package:bbnij/feature/dashboard/model/website_model.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/website/website_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

WebsiteListItem _item(String statusKey, {String? label, String? id = 'W1'}) => WebsiteListItem(
  id: id,
  name: 'Nasrin Fashion',
  host: 'nasrin.feriwala.shop',
  account: 'Nasrin',
  status: label ?? statusKey,
  statusKey: statusKey,
  connection: 'Not connected yet',
  lastSynced: 'Never',
);

class _PushCounter extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushes++;
}

void main() {
  group('awaiting admin approval', () {
    test('setup statuses wait for approval', () {
      for (final s in [
        'setup_pending',
        'deposit_pending',
        'development',
        'api_connection_pending',
        'pending',
        'pending_approval',
      ]) {
        expect(_item(s).awaitingApproval, isTrue, reason: s);
      }
    });

    test('approved websites (live, renewals, maintenance…) open Manage', () {
      for (final s in [
        'active',
        'maintenance',
        'low_wallet_balance',
        'grace_period',
        'domain_renewal_pending',
        'hosting_renewal_pending',
        'temporarily_disabled',
        'package_expired',
        'suspended',
      ]) {
        expect(_item(s).awaitingApproval, isFalse, reason: s);
      }
    });

    test('no status value: the label decides', () {
      expect(_item('', label: 'Setup pending').awaitingApproval, isTrue);
      expect(_item('', label: 'API connection pending').awaitingApproval, isTrue);
      expect(_item('', label: 'Active').awaitingApproval, isFalse);
      expect(_item('', label: 'Domain renewal pending').awaitingApproval, isFalse);
    });

    test('the list keeps the server status value', () {
      final items = WebsiteListItem.fromResponse(
        MyWebsitesResponseModel.fromJson({
          'data': [
            {
              'id': 'W1',
              'name': 'New shop',
              'host': 'new.feriwala.shop',
              'status': 'setup_pending',
              'status_label': 'Setup pending',
            },
            {
              'id': 'W2',
              'name': 'Live shop',
              'host': 'live.feriwala.shop',
              'status': 'active',
              'status_label': 'Active',
            },
          ],
          'allocations': [],
        }),
      );
      expect(items.map((i) => i.statusKey), ['setup_pending', 'active']);
      expect(items.map((i) => i.awaitingApproval), [true, false]);
    });
  });

  testWidgets('Manage on a website awaiting approval: toast, no navigation', (tester) async {
    final observer = _PushCounter();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => GetMaterialApp(
          navigatorObservers: [observer],
          home: Scaffold(
            body: SingleChildScrollView(
              child: WebsiteCard(item: _item('setup_pending', label: 'Setup pending')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final pushesBefore = observer.pushes;
    expect(find.byIcon(Icons.lock_clock_rounded), findsOneWidget);

    await tester.tap(find.text('Manage'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Admin has not approved your website yet'), findsOneWidget);
    expect(observer.pushes, pushesBefore);

    // Let the toast run out.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
