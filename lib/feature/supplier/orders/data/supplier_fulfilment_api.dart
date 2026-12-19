import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/supplier_fulfilment_model.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierFulfilmentApi {
  static final SupplierFulfilmentApi _singleton = SupplierFulfilmentApi._internal();
  SupplierFulfilmentApi._internal();
  static SupplierFulfilmentApi get instance => _singleton;

  /// `GET /supplier/fulfilment`: one page (20) of the supplier's
  /// commitments, newest first.
  Future<SupplierFulfilmentPageModel> fetchFulfilment({int page = 1}) async {
    try {
      final Response response = await getHttp(SupplierEndPoints.fulfilment(page: page));
      return SupplierFulfilmentPageModel.fromJson(_body(response));
    } on DioException catch (dioError) {
      throw _readableError(dioError);
    }
  }

  /// `GET /supplier/fulfilment/{commitment}`: one commitment with its
  /// status history. `404` for another supplier's.
  Future<SupplierFulfilmentModel> fetchCommitment(String commitment) async {
    try {
      final Response response = await getHttp(SupplierEndPoints.fulfilmentCommitment(commitment));
      return SupplierFulfilmentModel.fromJson(_body(response));
    } on DioException catch (dioError) {
      throw _readableError(dioError);
    }
  }

  /// `POST /supplier/fulfilment/{commitment}/advance`: makes one of the
  /// commitment's `available_actions`. [reason] is required for `decline`;
  /// [expectedReadyAt] for `confirm` when the commitment needs one.
  /// Returns the updated commitment; a move not allowed from the current
  /// status is a `422` whose message is thrown.
  Future<SupplierFulfilmentModel> advance(
    String commitment, {
    required String action,
    String? reason,
    DateTime? expectedReadyAt,
  }) async {
    try {
      final Response response = await postHttp(SupplierEndPoints.advanceFulfilment(commitment), {
        'action': action,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        if (expectedReadyAt != null) 'expected_ready_at': expectedReadyAt.toUtc().toIso8601String(),
      });
      final json = _body(response);
      final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
      return SupplierFulfilmentModel.fromJson(data);
    } on DioException catch (dioError) {
      throw _readableError(dioError);
    }
  }

  Map<String, dynamic> _body(Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data is String ? json.decode(response.data as String) : response.data;
      if (data is Map) return Map<String, dynamic>.from(data);
    }
    throw DataSource.DEFAULT.getFailure();
  }

  /// The first validation message, else the server's message or error;
  /// the original error when the server gave no reason.
  Object _readableError(DioException dioError) {
    final data = dioError.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        return Exception(first is List && first.isNotEmpty ? first.first.toString() : first.toString());
      }
      if (data.containsKey('message')) return Exception(data['message'].toString());
      if (data.containsKey('error')) return Exception(data['error'].toString());
    }
    return dioError;
  }
}
