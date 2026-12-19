import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../model/wallet_transaction_detail_model.dart';
import 'wallet_transaction_detail_api.dart';

final class WalletTransactionDetailRx extends RxResponseInt<WalletTransactionDetailModel> {
  static final WalletTransactionDetailRx _singleton = WalletTransactionDetailRx._internal();
  final WalletTransactionDetailApi _api = WalletTransactionDetailApi.instance;

  WalletTransactionDetailRx._internal()
      : super(
          empty: const WalletTransactionDetailModel(),
          dataFetcher: BehaviorSubject<WalletTransactionDetailModel>(),
        );

  static WalletTransactionDetailRx get instance => _singleton;

  ValueStream<WalletTransactionDetailModel> get getWalletTransactionDetailData => dataFetcher.stream;

  Future<WalletTransactionDetailModel> fetchWalletTransactionDetail(String id) async {
    try {
      final data = await _api.getWalletTransactionDetail(id);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }
}
