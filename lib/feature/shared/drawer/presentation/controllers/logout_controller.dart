import 'package:flutter/foundation.dart';

import '../../../../../helpers/auth_routing.dart';
import '../../../../../networks/api_access.dart';

/// State of the "Log out?" dialog: whether a logout is running, and the
/// supplier logout itself.
class LogoutController extends ChangeNotifier {
  bool isLoggingOut = false;
  bool _disposed = false;

  /// Marks a logout as started; false when one is already running.
  bool start() {
    if (isLoggingOut) return false;
    isLoggingOut = true;
    _notify();
    return true;
  }

  /// Lets the buttons be used again when the logout did not leave the
  /// screen.
  void reset() {
    isLoggingOut = false;
    _notify();
  }

  /// Ends a supplier session: revokes it on the server (a failure is only
  /// logged) and forgets it on this device either way.
  Future<void> logoutSupplier() async {
    try {
      await revokeSupplierSession();
    } catch (error) {
      debugPrint('Supplier logout API failed: $error');
    }
    await AuthRouting.clearSession();
  }

  /// `POST /supplier/auth/logout` through the Rx.
  @protected
  Future<void> revokeSupplierSession() => logoutRxObj.userLogout();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
