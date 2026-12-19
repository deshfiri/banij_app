import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/wallet_top_up_model.dart';

final class WalletTopUpApi {
  static final WalletTopUpApi _singleton = WalletTopUpApi._internal();
  WalletTopUpApi._internal();
  static WalletTopUpApi get instance => _singleton;

  /// `GET /wallet/top-up`: minimum, suggested amount and gateways.
  Future<WalletTopUpOptions> getTopUpOptions() async {
    try {
      final Response response = await getHttp(EndPoints.topWallet());
      if (response.statusCode == 200) {
        final data = response.data is String ? json.decode(response.data as String) : response.data;
        if (data is Map) return WalletTopUpOptions.fromJson(Map<String, dynamic>.from(data));
      }
      throw DataSource.DEFAULT.getFailure();
    } on DioException catch (dioError) {
      _throwReadable(dioError);
      rethrow;
    }
  }

  /// `POST /wallet/top-up` `{amount: "500.00", gateway}`: opens a session
  /// with the gateway and answers with its `redirect_url`.
  Future<WalletTopUpModel> topUpWallet(Map<String, dynamic> body) async {
    try {
      Response response = await postHttp(EndPoints.topWallet(), body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          return WalletTopUpModel.fromJson(response.data);
        } else if (response.data is String) {
          return WalletTopUpModel.fromRawJson(response.data);
        } else {
          return WalletTopUpModel.fromRawJson(json.encode(response.data));
        }
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } on DioException catch (dioError) {
      _throwReadable(dioError);
      rethrow;
    }
  }

  /// The first field error (`422` on `amount` / `gateway`), else `message`.
  void _throwReadable(DioException dioError) {
    final data = dioError.response?.data;
    if (data is! Map) return;
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      final text = first is List && first.isNotEmpty ? first.first.toString() : first?.toString();
      if (text != null && text.isNotEmpty) throw Exception(text);
    }
    if (data.containsKey('message')) throw Exception(data['message'].toString());
    if (data.containsKey('error')) throw Exception(data['error'].toString());
  }
}
