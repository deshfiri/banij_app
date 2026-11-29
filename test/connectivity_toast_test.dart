import 'dart:async';

import 'package:bbnij/helpers/toast.dart';
import 'package:bbnij/providers/connectivity_provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// A fake network: what the phone reports and whether the server answers,
/// plus a log of the toasts the provider asked for.
class FakeNetwork {
  final changes = StreamController<List<ConnectivityResult>>.broadcast();
  List<ConnectivityResult> networks = [ConnectivityResult.wifi];
  bool internet = true;
  int checks = 0;
  final toasts = <String>[];

  ConnectivityProvider provider() => ConnectivityProvider(
        networkChanges: changes.stream,
        currentNetworks: () async => networks,
        hasInternet: () async {
          checks++;
          return internet;
        },
        onOffline: () => toasts.add('offline'),
        onOnline: () => toasts.add('online'),
      );

  void change(List<ConnectivityResult> now, {bool? internet}) {
    networks = now;
    if (internet != null) this.internet = internet;
    changes.add(now);
  }
}

/// Runs [body] with a provider, then disposes it so no timer is left.
Future<void> withProvider(WidgetTester tester, FakeNetwork net, Future<void> Function(ConnectivityProvider p) body) async {
  final provider = net.provider();
  await tester.pump(); // first check
  try {
    await body(provider);
  } finally {
    provider.dispose();
  }
}

/// Lets a network change settle and its check finish.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  group('ConnectivityProvider toasts', () {
    testWidgets('online at start: no toast', (tester) async {
      final net = FakeNetwork();
      await withProvider(tester, net, (p) async {
        expect(p.isOffline, isFalse);
        expect(net.toasts, isEmpty);
      });
    });

    testWidgets('offline at start: one offline toast', (tester) async {
      final net = FakeNetwork()..networks = [ConnectivityResult.none];
      await withProvider(tester, net, (p) async {
        expect(p.isOffline, isTrue);
        expect(net.toasts, ['offline']);
      });
    });

    testWidgets('drop, then back: offline toast, then back-online toast', (tester) async {
      final net = FakeNetwork();
      await withProvider(tester, net, (p) async {
        net.change([ConnectivityResult.none]);
        await settle(tester);
        expect(p.isOffline, isTrue);
        expect(net.toasts, ['offline']);

        net.change([ConnectivityResult.mobile], internet: true);
        await settle(tester);
        expect(p.isOffline, isFalse);
        expect(net.toasts, ['offline', 'online']);
      });
    });

    testWidgets('one toast per drop, not one per re-check', (tester) async {
      final net = FakeNetwork()..internet = false;
      await withProvider(tester, net, (p) async {
        await tester.pump(const Duration(seconds: 30)); // several re-checks
        expect(net.checks, greaterThan(2));
        expect(net.toasts, ['offline']);
      });
    });

    testWidgets('Wi-Fi without internet counts as offline', (tester) async {
      final net = FakeNetwork()..internet = false;
      await withProvider(tester, net, (p) async {
        expect(p.isOffline, isTrue);
        expect(net.toasts, ['offline']);
      });
    });

    testWidgets('while offline it re-checks on its own (same Wi-Fi gets internet back)', (tester) async {
      final net = FakeNetwork()..internet = false;
      await withProvider(tester, net, (p) async {
        net.internet = true; // no network change event
        await tester.pump(const Duration(seconds: 9));
        expect(p.isOffline, isFalse);
        expect(net.toasts, ['offline', 'online']);
      });
    });

    testWidgets('a brief no-network blip while switching networks: no toast', (tester) async {
      final net = FakeNetwork();
      await withProvider(tester, net, (p) async {
        net.change([ConnectivityResult.none]);
        await tester.pump(const Duration(milliseconds: 300));
        net.change([ConnectivityResult.mobile]); // switched before it settled
        await settle(tester);
        expect(net.toasts, isEmpty);
      });
    });
  });

  for (final online in [false, true]) {
    testWidgets('ToastUtil shows the ${online ? 'back-online' : 'offline'} toast', (tester) async {
      await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => const GetMaterialApp(home: Scaffold()),
      ));
      online ? ToastUtil.showOnlineMessage() : ToastUtil.showOfflineMessage();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(online ? 'Back online' : 'No internet connection'), findsOneWidget);
      expect(find.byIcon(online ? Icons.wifi_rounded : Icons.wifi_off_rounded), findsOneWidget);
      // Let it close.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
