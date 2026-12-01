import 'package:bbnij/feature/partner_website/data/partner_website_api.dart';
import 'package:bbnij/feature/partner_website/model/website_integration_models.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_integration_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/website_integration_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> integrationJson({bool empty = false, bool retried = false}) => {
  'data': {
    'api_base': 'https://staging.deshfiri.com/api/storefront/v1',
    'credentials': empty
        ? []
        : [
            {
              'name': 'Storefront key',
              'key_id': 'sk_live_01JABCDEF',
              'hint': 'x9Q2',
              'status': 'active',
              'last_used_at': '2026-12-01T09:00:00+06:00',
            },
          ],
    'webhook': empty
        ? null
        : {
            'url': 'https://nasrin.shop/webhooks/banij',
            'secret_hint': 'a1b2',
            'is_active': true,
            'rotated_at': '2026-11-20T10:00:00+06:00',
            'previous_secret_expires_at': null,
          },
    'recent_calls': empty
        ? []
        : [
            {'method': 'get', 'path': '/products', 'status': 200, 'request_id': 'req_1', 'duration_ms': 84, 'at': '2026-12-01T09:00:00+06:00'},
            {'method': 'post', 'path': '/orders', 'status': 422, 'request_id': 'req_2', 'at': '2026-12-01T08:55:00+06:00'},
          ],
    'deliveries': empty
        ? []
        : [
            {'event_id': 'evt_1', 'event': 'product.updated', 'status': 'delivered', 'attempts': 1, 'response_code': 200, 'delivered_at': '2026-12-01T09:01:00+06:00'},
          ],
    'failures': empty || retried
        ? []
        : [
            {'event_id': 'evt_9', 'event': 'stock.changed', 'status': 'failed', 'attempts': 8, 'response_code': 500, 'last_error': 'Server error', 'failed_at': '2026-12-01T07:00:00+06:00'},
          ],
  },
};

class FakeIntegrationApi implements PartnerWebsiteApi {
  bool empty = false;
  bool syncTooSoon = false;
  final List<String> calls = [];

  @override
  Future<WebsiteIntegration> integration(String website) async {
    calls.add('integration');
    return WebsiteIntegration.fromJson(integrationJson(empty: empty));
  }

  @override
  Future<WebsiteIntegration> retryDelivery(String website, String eventId) async {
    calls.add('retry:$eventId');
    return WebsiteIntegration.fromJson(integrationJson(retried: true));
  }

  @override
  Future<void> syncStorefront(String website) async {
    calls.add('sync');
    if (syncTooSoon) throw const PartnerWebsiteException('Please wait a minute before syncing again.', statusCode: 422);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pump(WidgetTester tester, FakeIntegrationApi api, {bool dark = false, DateTime? connectedAt}) async {
  tester.view.physicalSize = const Size(320, 3600) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: WebsiteIntegrationScreen(
          websiteId: 'W1',
          websiteName: 'Nasrin Fashion',
          connectedAt: connectedAt,
          healthLabel: connectedAt == null ? null : 'Healthy',
          api: api,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('Parsing', () {
    test('credentials, webhook, calls, deliveries and failures', () {
      final i = WebsiteIntegration.fromJson(integrationJson());
      expect(i.apiBase, 'https://staging.deshfiri.com/api/storefront/v1');
      expect(i.credentials.single.keyId, 'sk_live_01JABCDEF');
      expect(i.credentials.single.hint, 'x9Q2');
      expect(i.credentials.single.isActive, isTrue);
      expect(i.webhook!.url, 'https://nasrin.shop/webhooks/banij');
      expect(i.webhook!.secretHint, 'a1b2');
      expect(i.recentCalls.first.method, 'GET');
      expect(i.recentCalls.last.statusCode, 422);
      expect(i.deliveries.single.eventLabel, 'Product updated');
      expect(i.failures.single.eventId, 'evt_9');
      expect(i.failures.single.error, 'Server error');
      expect(i.failures.single.attempts, 8);
    });

    test('nothing set up yet: empty lists and no webhook', () {
      final i = WebsiteIntegration.fromJson(integrationJson(empty: true));
      expect(i.credentials, isEmpty);
      expect(i.webhook, isNull);
      expect(i.recentCalls, isEmpty);
      expect(i.failures, isEmpty);
    });

    test('a revoked credential is not active', () {
      final c = IntegrationCredential.fromJson({'key_id': 'k', 'revoked_at': '2026-11-01T00:00:00Z'});
      expect(c.status, 'revoked');
      expect(c.isActive, isFalse);
    });
  });

  group('Controller', () {
    test('retry shows the integration the API returns', () async {
      final api = FakeIntegrationApi();
      final c = WebsiteIntegrationController('W1', api: api);
      await c.load();
      expect(c.integration!.failures, hasLength(1));
      expect(await c.retry(c.integration!.failures.single), isNull);
      expect(api.calls, contains('retry:evt_9'));
      expect(c.integration!.failures, isEmpty);
      c.dispose();
    });

    test('a second sync inside the minute returns the server message', () async {
      final api = FakeIntegrationApi();
      final c = WebsiteIntegrationController('W1', api: api);
      await c.load();
      expect(await c.sync(), isNull);
      expect(c.syncedAt, isNotNull);
      api.syncTooSoon = true;
      expect(await c.sync(), 'Please wait a minute before syncing again.');
      c.dispose();
    });
  });

  group('Screen', () {
    for (final dark in [false, true]) {
      testWidgets('everything set up (${dark ? 'dark' : 'light'})', (tester) async {
        await pump(tester, FakeIntegrationApi(), dark: dark, connectedAt: DateTime(2026, 11, 17));
        expect(tester.takeException(), isNull);
        for (final title in ['Credentials', 'Webhook', 'Failed synchronisation (1)', 'Recent deliveries', 'Recent calls']) {
          expect(find.text(title), findsOneWidget, reason: title);
        }
        expect(find.text('Storefront connected'), findsOneWidget);
        expect(find.text('sk_live_01JABCDEF'), findsOneWidget);
        expect(find.text('https://nasrin.shop/webhooks/banij'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        expect(find.text('Sync now'), findsOneWidget);
      });

      testWidgets('nothing set up yet, as on the website (${dark ? 'dark' : 'light'})', (tester) async {
        await pump(tester, FakeIntegrationApi()..empty = true, dark: dark);
        expect(tester.takeException(), isNull);
        expect(find.text('Not connected yet'), findsOneWidget);
        expect(find.text('First connected: Never'), findsOneWidget);
        expect(find.text('No credentials yet'), findsOneWidget);
        expect(find.text('No webhook address has been set for this storefront yet.'), findsOneWidget);
        expect(find.text('Nothing is waiting to be retried.'), findsOneWidget);
        expect(find.text('Nothing has been sent to this storefront yet.'), findsOneWidget);
        expect(find.text('Your storefront has not called yet.'), findsOneWidget);
      });
    }

    testWidgets('Retry resends the failed delivery', (tester) async {
      final api = FakeIntegrationApi();
      await pump(tester, api);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(api.calls, contains('retry:evt_9'));
      expect(find.text('Nothing is waiting to be retried.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });
}
