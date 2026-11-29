// TEMPORARY: renders supplier dashboard previews to PNG. Delete after use.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bbnij/constants/color.dart';
import 'package:bbnij/constants/app_translations.dart';
import 'package:bbnij/constants/image_const.dart';
import 'package:bbnij/feature/auth/model/response_model.dart';
import 'package:bbnij/feature/business/model/supplier_dashboard_model.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_dashboard/supplier_dashboard_content.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_dashboard/supplier_dashboard_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'supplier_dashboard_test.dart' show walletJson;

const out = String.fromEnvironment('OUT');

Future<void> loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT']!;
    final dir = '$root/bin/cache/artifacts/material_fonts';
    await loadFont('Roboto', ['Regular', 'Medium', 'Bold', 'Black'].map((w) => '$dir/Roboto-$w.ttf').toList());
    await loadFont('MaterialIcons', ['$dir/MaterialIcons-Regular.otf']);
  });

  final cases = {
    'approved': SupplierDashboardData(
      profile: const SupplierAccountModel(
        businessName: 'Dhaka Traders',
        contactPersonName: 'Rahim Uddin',
        status: 'approved',
        statusLabel: 'Approved',
        statusTone: 'success',
        isOperational: true,
      ),
      wallet: SupplierWalletModel.fromJson(walletJson),
      counts: const SupplierActivityCounts(offers: 18, listings: 42, fulfilment: 7),
    ),
    'kyc': SupplierDashboardData(
      profile: const SupplierAccountModel(
        contactPersonName: 'Rahim Uddin',
        status: 'kyc_pending',
        statusLabel: 'KYC pending',
        statusTone: 'warning',
      ),
      wallet: SupplierWalletModel.fromJson({'wallet': null, 'payable_totals': {}, 'recent_entries': []}),
    ),
  };

  for (final entry in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('preview ${entry.key} ${dark ? 'dark' : 'light'}', (tester) async {
        tester.view.physicalSize = const Size(390, 1500) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => GetMaterialApp(
            translations: AppTranslations(),
            locale: const Locale('en', 'US'),
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: dark ? Brightness.dark : Brightness.light,
              fontFamily: 'Roboto',
            ),
            home: RepaintBoundary(
              key: key,
              child: Scaffold(
                backgroundColor: dark ? darkBackground : lightBackground,
                body: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SupplierDashboardHero(
                        profile: entry.value.profile,
                        wallet: entry.value.wallet,
                        unreadCount: 3,
                        onMenu: () {},
                        onNotifications: () {},
                        onProfile: () {},
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 40.h),
                        child: SupplierDashboardContent(
                          data: entry.value,
                          isLoading: false,
                          error: null,
                          onRetry: () {},
                          onOpenApplication: () {},
                          onOpenHistory: () {},
                          onOpenAccount: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
        final ctx = key.currentContext!;
        await tester.runAsync(() async {
          for (final path in [whiteLogo, walletIconAsset, paidMediaIconAsset, verificationIconAsset, receiptIconAsset, subscriptionIconAsset]) {
            await precacheImage(AssetImage(path), ctx);
          }
        });
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/supplier_${entry.key}_${dark ? 'dark' : 'light'}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      });
    }
  }
}
