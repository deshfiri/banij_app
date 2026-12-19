import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// State of the Fulfilment decline dialog: the reason typed and the error
/// shown under it. Owns the reason field's controller and disposes it.
class SupplierDeclineReasonController extends ChangeNotifier {
  final reason = TextEditingController();

  /// Shown under the reason field; null when there is nothing to show.
  String? error;

  /// The reason, trimmed; null, with [error] saying one is required, when
  /// nothing was typed.
  String? submit() {
    final value = reason.text.trim();
    if (value.isEmpty) {
      error = 'supplier_fulfilment_decline_required'.tr;
      notifyListeners();
      return null;
    }
    return value;
  }

  /// Hides the error once the supplier types again.
  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }
}
