import 'package:flutter/widgets.dart';

import '../../../../../networks/api_access.dart';
import '../../model/supplier_withdrawal_model.dart';

/// Why a withdrawal request was not sent: the amount is not above zero or
/// no payout method with an id is chosen. [message] is the toast text.
class SupplierWithdrawalRequestInvalid implements Exception {
  final String message;

  const SupplierWithdrawalRequestInvalid(this.message);

  @override
  String toString() => message;
}

/// State of the withdrawal request sheet: the amount typed, the payout
/// method chosen (the default one, else the first, to start) and whether
/// the request is being sent.
class SupplierWithdrawalRequestController extends ChangeNotifier {
  final TextEditingController amountController = TextEditingController();

  /// Null when there is no method to choose.
  SupplierPayoutMethodModel? selectedMethod;
  bool isSubmitting = false;

  bool _disposed = false;

  SupplierWithdrawalRequestController(SupplierWithdrawalOptionsModel options) {
    if (options.methods.isNotEmpty) {
      selectedMethod = options.methods.firstWhere(
        (method) => method.isDefault,
        orElse: () => options.methods.first,
      );
    }
  }

  void selectMethod(SupplierPayoutMethodModel method) {
    selectedMethod = method;
    _notify();
  }

  /// Sends the request for the amount typed to [selectedMethod]. Throws
  /// [SupplierWithdrawalRequestInvalid], sending nothing, when the amount
  /// is not above zero or no method with an id is chosen. [isSubmitting]
  /// stays true once the request is sent (the sheet then closes); a failed
  /// request clears it before the error is rethrown.
  Future<void> submit() async {
    final amount = double.tryParse(amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      throw const SupplierWithdrawalRequestInvalid(
        'Please enter a valid withdrawal amount',
      );
    }
    final method = selectedMethod;
    if (method == null || method.id.isEmpty) {
      throw const SupplierWithdrawalRequestInvalid(
        'Please select a payout method',
      );
    }
    isSubmitting = true;
    _notify();
    try {
      await requestWithdrawal(amount: amount, payoutMethodId: method.id);
    } catch (_) {
      isSubmitting = false;
      _notify();
      rethrow;
    }
  }

  /// The request through the Rx (`POST /supplier/withdrawals`).
  @protected
  Future<void> requestWithdrawal({
    required double amount,
    required String payoutMethodId,
  }) => supplierWithdrawalRxObj.requestWithdrawal(
    amount: amount,
    payoutMethodId: payoutMethodId,
  );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    amountController.dispose();
    super.dispose();
  }
}
