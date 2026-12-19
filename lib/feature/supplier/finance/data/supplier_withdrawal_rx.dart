import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_withdrawal_detail_model.dart';
import '../model/supplier_withdrawal_model.dart';
import 'supplier_withdrawal_api.dart';

final class SupplierWithdrawalRx extends RxResponseInt<List<SupplierWithdrawalModel>> {
  static final SupplierWithdrawalRx _singleton = SupplierWithdrawalRx._internal();
  final SupplierWithdrawalApi _api = SupplierWithdrawalApi.instance;

  SupplierWithdrawalRx._internal()
      : super(
          empty: const [],
          dataFetcher: BehaviorSubject<List<SupplierWithdrawalModel>>(),
        );
  static SupplierWithdrawalRx get instance => _singleton;

  ValueStream<List<SupplierWithdrawalModel>> get withdrawalsData => dataFetcher.stream;

  /// The supplier's withdrawal requests (`GET /supplier/withdrawals`).
  Future<List<SupplierWithdrawalModel>> fetchWithdrawals() async {
    try {
      final data = await _api.fetchWithdrawals();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  // One withdrawal, the options and a new request are kept off the list
  // stream.

  Future<SupplierWithdrawalDetailModel> fetchWithdrawal(String id) =>
      rxRequest('Supplier withdrawal request', () => _api.fetchWithdrawal(id));

  Future<SupplierWithdrawalOptionsModel> fetchOptions() =>
      rxRequest('Supplier withdrawal options request', _api.fetchOptions);

  Future<Map<String, dynamic>> requestWithdrawal({required double amount, required String payoutMethodId}) =>
      rxRequest(
        'Supplier withdrawal request submission',
        () => _api.requestWithdrawal(amount: amount, payoutMethodId: payoutMethodId),
      );
}
