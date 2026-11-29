import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../networks/endpoints.dart' as endpoints;

/// Whether the app can reach the internet. Calls [onOffline] when it is
/// lost (also at start) and [onOnline] when it comes back — the app shows a
/// toast for each.
///
/// A network change (Wi-Fi, mobile data, none) triggers a check; a network
/// alone is not enough, so the check also opens a connection to the API
/// server. While offline it re-checks every [offlineRecheck], since getting
/// internet back on the same Wi-Fi raises no network change.
class ConnectivityProvider extends ChangeNotifier {
  final Future<List<ConnectivityResult>> Function() _currentNetworks;
  final Future<bool> Function() _hasInternet;

  /// The internet was lost (or is missing at start).
  final VoidCallback? onOffline;

  /// The internet is back after being lost.
  final VoidCallback? onOnline;

  /// How often to re-check while offline.
  final Duration offlineRecheck;

  /// Wait after a network change before checking (switching from Wi-Fi to
  /// mobile data briefly reports no network).
  final Duration settle;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _settleTimer;
  Timer? _recheckTimer;

  bool? _online; // null until the first check ends
  bool _checking = false;
  bool _disposed = false;

  ConnectivityProvider({
    Stream<List<ConnectivityResult>>? networkChanges,
    Future<List<ConnectivityResult>> Function()? currentNetworks,
    Future<bool> Function()? hasInternet,
    this.onOffline,
    this.onOnline,
    this.offlineRecheck = const Duration(seconds: 8),
    this.settle = const Duration(milliseconds: 800),
  })  : _currentNetworks = currentNetworks ?? Connectivity().checkConnectivity,
        _hasInternet = hasInternet ?? reachesApiServer {
    _subscription = (networkChanges ?? Connectivity().onConnectivityChanged).listen((_) {
      _settleTimer?.cancel();
      _settleTimer = Timer(settle, checkNow);
    });
    checkNow();
  }

  /// No internet (known after the first check; false before it).
  bool get isOffline => _online == false;

  /// A check is running.
  bool get isChecking => _checking;

  /// Checks now: any network at all, then whether the API server answers.
  Future<void> checkNow() async {
    if (_checking || _disposed) return;
    _checking = true;
    bool online;
    try {
      final networks = await _currentNetworks();
      final hasNetwork = networks.any((n) => n != ConnectivityResult.none);
      online = hasNetwork && await _hasInternet();
    } catch (_) {
      online = false;
    }
    _checking = false;
    if (_disposed) return;
    _setOnline(online);
  }

  void _setOnline(bool online) {
    final previous = _online;
    _online = online;
    if (online) {
      _recheckTimer?.cancel();
      _recheckTimer = null;
      if (previous == false) onOnline?.call();
    } else {
      _recheckTimer ??= Timer.periodic(offlineRecheck, (_) => checkNow());
      // Once per drop: not again on every offline re-check.
      if (previous != false) onOffline?.call();
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Opens (and closes) a TCP connection to the API server: true when it
  /// answers within 5 seconds. Always true on the web (no raw sockets).
  static Future<bool> reachesApiServer() async {
    if (kIsWeb) return true;
    final uri = Uri.parse(endpoints.url);
    try {
      final socket = await Socket.connect(
        uri.host,
        uri.hasPort ? uri.port : (uri.scheme == 'http' ? 80 : 443),
        timeout: const Duration(seconds: 5),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _settleTimer?.cancel();
    _recheckTimer?.cancel();
    super.dispose();
  }
}
