import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/wallet_transaction_detail_model.dart';

/// `GET /wallet/transactions/{id}`: one wallet movement with its ledger
/// entries.
final class WalletTransactionDetailApi {
  static final WalletTransactionDetailApi _singleton = WalletTransactionDetailApi._internal();
  WalletTransactionDetailApi._internal();
  static WalletTransactionDetailApi get instance => _singleton;

  Future<WalletTransactionDetailModel> getWalletTransactionDetail(String id) async {
    try {
      final response = await getHttp(EndPoints.walletListDetails(id));
      if (response.statusCode == 200 || response.statusCode == 201) {
        return WalletTransactionDetailModel.fromJson(response.data);
      }
      throw DataSource.DEFAULT.getFailure();
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      if (data is Map && data['error'] != null) {
        throw Exception(data['error'].toString());
      }
      rethrow;
    }
  }
}
