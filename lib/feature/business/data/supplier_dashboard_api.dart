import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../networks/dio/dio.dart';
import '../../../networks/endpoints.dart';
import '../../../networks/exception_handler/data_source.dart';
import '../../auth/model/response_model.dart';
import '../model/supplier_dashboard_model.dart';

/// Supplier dashboard requests (supplier bearer token).
final class SupplierDashboardApi {
  static final SupplierDashboardApi _singleton = SupplierDashboardApi._internal();
  SupplierDashboardApi._internal();
  static SupplierDashboardApi get instance => _singleton;

  /// `GET /supplier/auth/me`: the supplier and their approval status.
  Future<SupplierAccountModel> fetchProfile() async {
    final json = await _getJson(EndPoints.supplierMe());
    final body = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    return SupplierAccountModel.fromJson(body);
  }

  /// `GET /supplier/wallet`: balances, payable totals, latest entries.
  Future<SupplierWalletModel> fetchWallet() async =>
      SupplierWalletModel.fromJson(await _getJson(EndPoints.supplierWallet()));

  /// `meta.total` of a paginated supplier list (first page only).
  Future<int?> fetchTotal(String path) async {
    final meta = (await _getJson(path))['meta'];
    final total = meta is Map ? meta['total'] : null;
    return total is num ? total.toInt() : int.tryParse(total?.toString() ?? '');
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    try {
      final Response response = await getHttp(path);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is String ? json.decode(response.data as String) : response.data;
        if (data is Map) return Map<String, dynamic>.from(data);
      }
      throw DataSource.DEFAULT.getFailure();
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      if (data is Map && data.containsKey('message')) {
        throw Exception(data['message'].toString());
      } else if (data is Map && data.containsKey('error')) {
        throw Exception(data['error'].toString());
      }
      rethrow;
    }
  }
}
