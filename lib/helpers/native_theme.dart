import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tells Android the app's own light/dark setting (Android 12+), so the
/// system launch screen shown before Flutter starts matches it instead of
/// the phone-wide setting. No-op on other platforms and older Android.
abstract final class NativeTheme {
  static const MethodChannel _channel = MethodChannel('bbnij/theme');

  static Future<void> syncNightMode(bool dark) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('setAppNightMode', {'dark': dark});
    } catch (error) {
      // Cosmetic only: never let this break theme switching.
      debugPrint('NativeTheme.syncNightMode failed: $error');
    }
  }
}
