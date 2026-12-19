import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../../dashboard/model/supplier_dashboard_model.dart';
import 'supplier_wallet_api.dart';

final class SupplierWalletRx extends RxResponseInt<SupplierWalletModel> {
  static final SupplierWalletRx _singleton = SupplierWalletRx._internal();
  final SupplierWalletApi _api = SupplierWalletApi.instance;

  SupplierWalletRx._internal()
      : super(
          empty: const SupplierWalletModel(),
          dataFetcher: BehaviorSubject<SupplierWalletModel>(),
        );
  static SupplierWalletRx get instance => _singleton;

  ValueStream<SupplierWalletModel> get walletData => dataFetcher.stream;

  /// Balances, payable totals and the latest entries (`GET /supplier/wallet`).
  Future<SupplierWalletModel> fetchWallet() async {
    try {
      final data = await _api.fetchWallet();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// The statement (`GET /supplier/wallet/transactions`). Kept off the
  /// wallet stream.
  Future<SupplierWalletModel> fetchStatement() =>
      rxRequest('Supplier wallet statement request', _api.fetchWalletTransactions);
}
