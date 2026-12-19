import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/supplier_listing_batch_model.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierListingBatchApi {
  static final SupplierListingBatchApi _singleton = SupplierListingBatchApi._internal();
  SupplierListingBatchApi._internal();
  static SupplierListingBatchApi get instance => _singleton;

  Future<List<SupplierListingBatchModel>> fetchBatches() async {
    final response = await getHttp(SupplierEndPoints.listingBatches());
    final json = _responseJson(response);
    final data = json['data'];
    final rows = data is List
        ? data
        : data is Map && data['data'] is List
        ? data['data'] as List
        : const [];

    return rows
        .whereType<Map>()
        .map(
          (row) => SupplierListingBatchModel.fromJson(
            Map<String, dynamic>.from(row),
          ),
        )
        .toList(growable: false);
  }

  Future<SupplierListingBatchModel> createBatch(String title) async {
    final body = title.trim().isEmpty
        ? const <String, dynamic>{}
        : {'title': title.trim()};
    final response = await postHttp(SupplierEndPoints.listingBatches(), body);
    final json = _responseJson(response);
    final data = json['data'];
    final row = data is Map ? Map<String, dynamic>.from(data) : json;
    return SupplierListingBatchModel.fromJson(row);
  }

  Future<SupplierListingBatchModel> fetchBatch(String lot) async {
    final response = await getHttp(SupplierEndPoints.listingBatch(lot));
    final json = _responseJson(response);
    final data = json['data'];
    return SupplierListingBatchModel.fromJson(
      data is Map ? Map<String, dynamic>.from(data) : json,
    );
  }

  Future<Map<String, dynamic>> submitBatch(String lot) async {
    final response = await postHttp(SupplierEndPoints.submitListingBatch(lot));
    return _responseJson(response);
  }

  Future<void> archiveBatch(String lot) async {
    final response = await postHttp(SupplierEndPoints.archiveListingBatch(lot));
    _responseJson(response);
  }

  Future<void> addBatchItem(String lot, Map<String, dynamic> payload) async {
    final response = await postHttp(
      SupplierEndPoints.listingBatchItems(lot),
      payload,
    );
    _responseJson(response);
  }

  Future<void> updateBatchItem(
    String lot,
    String item,
    Map<String, dynamic> payload,
  ) async {
    final response = await patchHttp(
      SupplierEndPoints.listingBatchItem(lot, item),
      payload,
    );
    _responseJson(response);
  }

  Future<void> archiveBatchItem(String lot, String item) async {
    final response = await postHttp(
      SupplierEndPoints.archiveListingBatchItem(lot, item),
    );
    _responseJson(response);
  }

  Map<String, dynamic> _responseJson(Response response) {
    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw DataSource.DEFAULT.getFailure();
    }
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    if (response.data is String) {
      final decoded = jsonDecode(response.data as String);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    }
    return const {};
  }
}
