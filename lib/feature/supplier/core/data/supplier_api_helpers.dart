import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/exception_handler/data_source.dart';

/// `GET` [path] and returns its JSON object. Any other answer throws the
/// default failure; a server error with a `message` (or `error`) throws that
/// text as an [Exception] so it can be shown as it is.
Future<Map<String, dynamic>> supplierGetJson(String path) async {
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

/// Throws the default failure unless a write was accepted (200, 201 or 204).
void supplierEnsureSuccess(Response response) {
  if (response.statusCode != 200 && response.statusCode != 201 && response.statusCode != 204) {
    throw DataSource.DEFAULT.getFailure();
  }
}

/// `POST` [path] (with [data] as the body, if any) and throws unless it was
/// accepted, the same way as [supplierGetJson]: a server `message` (or
/// `error`) is thrown as an [Exception] so it can be shown as it is.
Future<Response> supplierPost(String path, [dynamic data]) async {
  try {
    final Response response = await postHttp(path, data);
    supplierEnsureSuccess(response);
    return response;
  } on DioException catch (dioError) {
    final body = dioError.response?.data;
    if (body is Map && body.containsKey('message')) {
      throw Exception(body['message'].toString());
    } else if (body is Map && body.containsKey('error')) {
      throw Exception(body['error'].toString());
    }
    rethrow;
  }
}

/// `PUT` [path] with [data] as the body; errors as in [supplierPost].
Future<Response> supplierPut(String path, [dynamic data]) async {
  try {
    final Response response = await putHttp(path, data);
    supplierEnsureSuccess(response);
    return response;
  } on DioException catch (dioError) {
    final body = dioError.response?.data;
    if (body is Map && body.containsKey('message')) {
      throw Exception(body['message'].toString());
    } else if (body is Map && body.containsKey('error')) {
      throw Exception(body['error'].toString());
    }
    rethrow;
  }
}

/// `PATCH` [path] with [data] as the body; errors as in [supplierPost].
Future<Response> supplierPatch(String path, [dynamic data]) async {
  try {
    final Response response = await patchHttp(path, data);
    supplierEnsureSuccess(response);
    return response;
  } on DioException catch (dioError) {
    final body = dioError.response?.data;
    if (body is Map && body.containsKey('message')) {
      throw Exception(body['message'].toString());
    } else if (body is Map && body.containsKey('error')) {
      throw Exception(body['error'].toString());
    }
    rethrow;
  }
}
