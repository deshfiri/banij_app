import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../networks/dio/dio.dart';
import '../../../networks/exception_handler/data_source.dart';
import '../model/supplier_allocation_model.dart';
import 'supplier_endpoints.dart';

final class SupplierAllocationApi {
  static final SupplierAllocationApi _singleton = SupplierAllocationApi._internal();
  SupplierAllocationApi._internal();
  static SupplierAllocationApi get instance => _singleton;

  /// `GET /supplier/allocations`: one page (20 lines) of the order lines
  /// allocated to the supplier, newest first, each with its rate and payable.
  Future<SupplierAllocationPageModel> fetchAllocations({int page = 1}) async {
    try {
      final Response response = await getHttp(SupplierEndPoints.allocations(page: page));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is String ? json.decode(response.data as String) : response.data;
        if (data is Map) return SupplierAllocationPageModel.fromJson(Map<String, dynamic>.from(data));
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
