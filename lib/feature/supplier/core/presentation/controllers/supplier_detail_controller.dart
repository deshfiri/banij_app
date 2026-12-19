import 'package:flutter/foundation.dart';

import '../../../../../helpers/error_message.dart';

/// State of a supplier detail screen (withdrawal, allocated order,
/// fulfilment commitment): the one record it shows, loaded by [load] (an Rx
/// method; tests pass a fake).
class SupplierDetailController<T> extends ChangeNotifier {
  final Future<T> Function() load;

  SupplierDetailController(this.load);

  /// Null until the first load succeeds; kept on screen while reloading.
  T? record;
  bool isLoading = true;

  /// Why the last load failed; empty when there is no readable reason.
  String? error;

  int _request = 0;
  bool _disposed = false;

  /// Loads the record. A pull to refresh passes [showLoader] false so the
  /// failed state stays until the new answer arrives.
  Future<void> refresh({bool showLoader = true}) async {
    final request = ++_request;
    if (showLoader) {
      isLoading = true;
      error = null;
      _notify();
    }
    try {
      final result = await load();
      if (request != _request) return;
      record = result;
      error = null;
    } catch (e) {
      debugPrint('Supplier detail request failed: $e');
      if (request == _request) error = e.readableApiError;
    } finally {
      if (request == _request) {
        isLoading = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
