import 'package:bbnij/feature/partner_website/data/partner_website_api.dart';
import 'package:bbnij/feature/partner_website/model/website_settings_models.dart';
import 'package:bbnij/feature/partner_website/presentation/controllers/website_settings_controller.dart';
import 'package:bbnij/feature/partner_website/presentation/website_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> settingsData({String status = 'active', String? logo}) => {
  'id': 'W1',
  'name': 'Nasrin Fashion',
  'host': 'nasrin.deshfiri.shop',
  'status': status,
  'tagline': 'Sarees and more',
  'about': null,
  'theme': 'classic',
  'primary_color': '#1F2937',
  'secondary_color': '#f97316',
  'logo_url': logo,
  'banner_url': null,
  'banner_link_url': null,
  'contact': {'email': 'shop@example.com', 'phone': '01700000000', 'address': null},
  'lifecycle': {'maintenance_message': null},
};

Map<String, dynamic> settingsJson({bool smsLocked = false, bool smsEffective = false}) => {
  'data': settingsData(),
  'themes': [
    {'value': 'classic', 'label': 'Classic'},
    {'value': 'modern', 'label': 'Modern'},
    {'value': 'minimal', 'label': 'Minimal'},
  ],
  'image_limits': {
    'max_bytes': 2097152,
    'accepted': ['image/jpeg', 'image/png', 'image/webp'],
  },
  'sms_verification': {'enabled': false, 'locked': smsLocked, 'effective': smsEffective},
};

class FakeSettingsApi implements PartnerWebsiteApi {
  bool smsLocked = false;
  bool smsEffective = false;
  PartnerWebsiteException? saveError;
  Map<String, dynamic>? savedBody;
  final List<String> calls = [];

  @override
  Future<WebsiteSettingsPage> settings(String website) async {
    calls.add('settings');
    return WebsiteSettingsPage.fromJson(settingsJson(smsLocked: smsLocked, smsEffective: smsEffective));
  }

  @override
  Future<WebsiteSettings> saveSettings(String website, WebsiteSettingsInput input) async {
    calls.add('save');
    if (saveError != null) throw saveError!;
    savedBody = input.toJson();
    return WebsiteSettings.fromJson({
      ...settingsData(),
      'name': input.name.trim(),
      'tagline': input.tagline,
      'theme': input.theme,
      'primary_color': input.primaryColor,
      'secondary_color': input.secondaryColor,
    });
  }

  @override
  Future<WebsiteSettings> uploadImage(
    String website,
    WebsiteImageAsset asset, {
    required String filePath,
    required String fileName,
  }) async {
    calls.add('upload:${asset.path}');
    return WebsiteSettings.fromJson(settingsData(logo: 'https://cdn.example.com/logo.png'));
  }

  @override
  Future<WebsiteSettings> setSmsVerification(String website, {required bool enabled}) async {
    calls.add('sms:$enabled');
    return WebsiteSettings.fromJson(settingsData());
  }

  @override
  Future<WebsiteSettings> setStoreMaintenance(String website, {required bool enabled, String? message}) async {
    calls.add('maintenance:$enabled');
    return WebsiteSettings.fromJson({
      ...settingsData(status: enabled ? 'maintenance' : 'active'),
      'lifecycle': {'maintenance_message': message},
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pumpSettings(WidgetTester tester, FakeSettingsApi api, {bool dark = false, bool keepSize = false}) async {
  if (!keepSize) tester.view.physicalSize = const Size(320, 3000) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => WebsiteSettingsScreen(websiteId: 'W1', api: api)),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('Parsing and rules', () {
    test('settings page: profile, themes, image limits and SMS', () {
      final page = WebsiteSettingsPage.fromJson(settingsJson(smsLocked: true, smsEffective: true));
      expect(page.settings.name, 'Nasrin Fashion');
      expect(page.settings.primaryColor, '#1f2937'); // lowercased
      expect(page.settings.contactEmail, 'shop@example.com');
      expect(page.themes.map((t) => t.value), ['classic', 'modern', 'minimal']);
      expect(page.imageLimits.accepted, ['jpeg', 'png', 'webp']);
      expect(page.imageLimits.typesLabel, 'JPEG, PNG or WebP');
      expect(page.imageLimits.sizeLabel, '2 MB');
      expect(page.smsVerification.locked, isTrue);
      expect(page.smsVerification.effective, isTrue);
    });

    test('save body: every field, empty optional text as null, lowercase colours', () {
      const input = WebsiteSettingsInput(
        name: '  Nasrin Fashion ',
        tagline: '   ',
        theme: 'modern',
        primaryColor: '#ABCDEF',
        secondaryColor: '#f97316',
      );
      expect(input.toJson(), {
        'name': 'Nasrin Fashion',
        'tagline': null,
        'about': null,
        'theme': 'modern',
        'primary_color': '#abcdef',
        'secondary_color': '#f97316',
        'contact_email': null,
        'contact_phone': null,
        'contact_address': null,
        'banner_link_url': null,
      });
    });

    test('image limits accept by extension or mime type', () {
      const limits = WebsiteImageLimits();
      expect(limits.acceptsFile('logo.JPG'), isTrue);
      expect(limits.acceptsFile('banner.webp'), isTrue);
      expect(limits.acceptsFile('photo.heic'), isFalse);
      expect(limits.acceptsFile('noextension'), isFalse);
    });

    test('rules: name, email, banner link, colours', () {
      expect(WebsiteSettingsRules.name(' '), isNotNull);
      expect(WebsiteSettingsRules.name('A'), isNotNull);
      expect(WebsiteSettingsRules.name('Nasrin'), isNull);
      expect(WebsiteSettingsRules.email(''), isNull);
      expect(WebsiteSettingsRules.email('nope'), isNotNull);
      expect(WebsiteSettingsRules.email('a@b.co'), isNull);
      expect(WebsiteSettingsRules.bannerLink('/collections/sarees'), isNull);
      expect(WebsiteSettingsRules.bannerLink('https://example.com/sale'), isNull);
      expect(WebsiteSettingsRules.bannerLink('http://example.com'), isNotNull);
      expect(WebsiteSettingsRules.bannerLink('//evil.com'), isNotNull);
      expect(WebsiteColors.normalise('F97316'), '#f97316');
      expect(WebsiteColors.normalise('#fff'), isNull);
      expect(WebsiteColors.fromColor(const Color(0xFF1F2937)), '#1f2937');
    });

    test('422 field errors are kept per field', () {
      final errors = PartnerWebsiteApi.fieldErrorsFor({
        'message': 'The given data was invalid.',
        'errors': {
          'name': ['The name has already been taken.'],
          'primary_color': 'Invalid colour.',
        },
      });
      expect(errors, {'name': 'The name has already been taken.', 'primary_color': 'Invalid colour.'});
    });
  });

  group('Controller', () {
    test('load fills the form; edits make it dirty; save sends the draft', () async {
      final api = FakeSettingsApi();
      final c = WebsiteSettingsController('W1', api: api);
      await c.load();
      expect(c.name.text, 'Nasrin Fashion');
      expect(c.isDirty, isFalse);

      c.tagline.text = 'New season sarees';
      c.setTheme('modern');
      expect(c.isDirty, isTrue);

      expect(await c.save(), isNull);
      expect(api.savedBody!['tagline'], 'New season sarees');
      expect(api.savedBody!['theme'], 'modern');
      expect(c.isDirty, isFalse);
      expect(c.hasSavedChanges, isTrue);
      c.dispose();
    });

    test('a 422 save keeps the draft and the field messages', () async {
      final api = FakeSettingsApi()
        ..saveError = const PartnerWebsiteException(
          'The name has already been taken.',
          statusCode: 422,
          fieldErrors: {'name': 'The name has already been taken.'},
        );
      final c = WebsiteSettingsController('W1', api: api);
      await c.load();
      c.name.text = 'Taken Name';
      expect(await c.save(), 'The name has already been taken.');
      expect(c.fieldError('name'), 'The name has already been taken.');
      expect(c.isDirty, isTrue);
      c.clearFieldError('name');
      expect(c.fieldError('name'), isNull);
      c.dispose();
    });

    test('images: wrong type or too big is refused before uploading', () async {
      final api = FakeSettingsApi();
      final c = WebsiteSettingsController('W1', api: api);
      await c.load();
      expect(
        await c.uploadImage(WebsiteImageAsset.logo, filePath: '/x/a.heic', fileName: 'a.heic', bytes: 1000),
        isNotNull,
      );
      expect(
        await c.uploadImage(WebsiteImageAsset.logo, filePath: '/x/a.png', fileName: 'a.png', bytes: 3 * 1024 * 1024),
        isNotNull,
      );
      expect(api.calls.where((x) => x.startsWith('upload')), isEmpty);

      expect(await c.uploadImage(WebsiteImageAsset.logo, filePath: '/x/a.png', fileName: 'a.png', bytes: 5000), isNull);
      expect(api.calls, contains('upload:logo'));
      expect(c.page!.settings.logoUrl, 'https://cdn.example.com/logo.png');
      c.dispose();
    });

    test('an upload does not wipe unsaved form edits', () async {
      final c = WebsiteSettingsController('W1', api: FakeSettingsApi());
      await c.load();
      c.tagline.text = 'Typed but not saved';
      await c.uploadImage(WebsiteImageAsset.logo, filePath: '/x/a.png', fileName: 'a.png', bytes: 5000);
      expect(c.tagline.text, 'Typed but not saved');
      expect(c.isDirty, isTrue);
      c.dispose();
    });

    test('SMS: the shop choice updates; a locked setting is not sent', () async {
      final api = FakeSettingsApi();
      final c = WebsiteSettingsController('W1', api: api);
      await c.load();
      expect(await c.setSmsVerification(true), isNull);
      expect(c.page!.smsVerification.enabled, isTrue);
      expect(c.page!.smsVerification.effective, isTrue);

      final lockedApi = FakeSettingsApi()..smsLocked = true;
      final locked = WebsiteSettingsController('W1', api: lockedApi);
      await locked.load();
      await locked.setSmsVerification(true);
      expect(lockedApi.calls.where((x) => x.startsWith('sms')), isEmpty);
      c.dispose();
      locked.dispose();
    });

    test('maintenance shows the returned status', () async {
      final c = WebsiteSettingsController('W1', api: FakeSettingsApi());
      await c.load();
      await c.setMaintenance(true, message: 'Back soon');
      expect(c.page!.settings.inMaintenance, isTrue);
      expect(c.page!.settings.maintenanceMessage, 'Back soon');
      c.dispose();
    });
  });

  group('Screen', () {
    for (final dark in [false, true]) {
      testWidgets('renders every section on a small phone (${dark ? 'dark' : 'light'})', (tester) async {
        await pumpSettings(tester, FakeSettingsApi(), dark: dark);
        expect(tester.takeException(), isNull);
        // Each section shows on its card and on its header jump chip.
        for (final text in ['Brand', 'Information', 'Look', 'Contact', 'Store controls']) {
          expect(find.text(text), findsWidgets, reason: text);
        }
        expect(find.text('Brand'), findsNWidgets(2)); // the first chip is on screen
        expect(find.text('Instant'), findsNWidgets(2)); // Brand and Store controls
        expect(find.text('15/160'), findsOneWidget); // tagline counter
        expect(find.text('Logo'), findsOneWidget);
        expect(find.text('Banner'), findsOneWidget);
        expect(find.text('Order confirmation by SMS'), findsOneWidget);
        expect(find.text('Maintenance mode'), findsOneWidget);
        expect(find.text('All changes saved'), findsOneWidget);
      });
    }

    testWidgets('a successful save closes the screen', (tester) async {
      final api = FakeSettingsApi();
      await pumpSettings(tester, api);
      await tester.enterText(find.widgetWithText(TextFormField, 'Sarees and more'), 'Fresh tagline');
      await tester.pump();
      await tester.tap(find.text('Save settings'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(api.savedBody!['tagline'], 'Fresh tagline');
      expect(find.text('open'), findsOneWidget); // back where it was opened from
      expect(find.text('Website settings'), findsNothing);
    });

    testWidgets('a server field error shows under its field', (tester) async {
      final api = FakeSettingsApi()
        ..saveError = const PartnerWebsiteException(
          'This email is not allowed.',
          statusCode: 422,
          fieldErrors: {'contact_email': 'This email is not allowed.'},
        );
      await pumpSettings(tester, api);
      await tester.enterText(find.widgetWithText(TextFormField, 'Sarees and more'), 'Fresh tagline');
      await tester.pump();
      expect(find.text('Unsaved changes'), findsOneWidget);

      await tester.tap(find.text('Save settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(api.calls, contains('save'));
      expect(find.text('This email is not allowed.'), findsWidgets);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('an invalid field stops the save', (tester) async {
      final api = FakeSettingsApi();
      await pumpSettings(tester, api);
      await tester.enterText(find.widgetWithText(TextFormField, 'Nasrin Fashion'), '');
      await tester.tap(find.text('Save settings'));
      await tester.pump();
      expect(find.text('Enter the website name.'), findsOneWidget);
      expect(api.calls, isNot(contains('save')));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('a header chip scrolls to its section', (tester) async {
      tester.view.physicalSize = const Size(320, 640) * 2;
      await pumpSettings(tester, FakeSettingsApi(), keepSize: true);
      expect(find.text('Order confirmation by SMS').hitTestable(), findsNothing);
      // The chip row scrolls sideways; bring the last chip into view.
      await tester.drag(find.text('Brand').first, const Offset(-1200, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Store controls').first);
      await tester.pumpAndSettle();
      expect(find.text('Order confirmation by SMS').hitTestable(), findsOneWidget);
    });

    testWidgets('leaving with unsaved changes asks first', (tester) async {
      await pumpSettings(tester, FakeSettingsApi());
      await tester.enterText(find.widgetWithText(TextFormField, 'Sarees and more'), 'Changed');
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Discard')));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  });
}
