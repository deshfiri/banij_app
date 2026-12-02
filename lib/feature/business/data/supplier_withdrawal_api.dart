import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../networks/dio/dio.dart';
import '../../../networks/exception_handler/data_source.dart';
import '../model/supplier_withdrawal_model.dart';
import 'supplier_endpoints.dart';

class SupplierWithdrawalApi {
  SupplierWithdrawalApi._();

  static final SupplierWithdrawalApi instance = SupplierWithdrawalApi._();

  Future<List<SupplierWithdrawalModel>> fetchWithdrawals() async {
    final response = await getHttp(SupplierEndPoints.withdrawals());
    final json = _responseJson(response);
    final body = json['data'];
    final rows = body is List
        ? body
        : body is Map && body['data'] is List
        ? body['data'] as List
        : const [];
    return rows
        .whereType<Map>()
        .map(
          (row) =>
              SupplierWithdrawalModel.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList(growable: false);
  }

  Future<SupplierWithdrawalOptionsModel> fetchOptions() async {
    final response = await getHttp(SupplierEndPoints.withdrawalOptions());
    return SupplierWithdrawalOptionsModel.fromJson(_responseJson(response));
  }

  Future<Map<String, dynamic>> requestWithdrawal({
    required double amount,
    required String payoutMethodId,
  }) async {
    final response = await postHttp(SupplierEndPoints.withdrawals(), {
      'amount': amount.toStringAsFixed(2),
      'payout_method_id': payoutMethodId,
    });
    return _responseJson(response);
  }

  Map<String, dynamic> _responseJson(Response response) {
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw DataSource.DEFAULT.getFailure();
    }
    final data = response.data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String) {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    if (data != null) {
      final decoded = jsonDecode(jsonEncode(data));
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return const {};
  }
}
