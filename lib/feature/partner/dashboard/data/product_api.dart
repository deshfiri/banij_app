import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/my_product_model.dart';
import '../model/my_product_website_model.dart';

final class MyProductApi {
  static final MyProductApi _singleton = MyProductApi._internal();
  MyProductApi._internal();
  static MyProductApi get instance => _singleton;

  Future<MyProductResponseModel> getProducts(String endpoint) async {
    try {
      Response response = await getHttp(endpoint);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic> || response.data is List) {
          return MyProductResponseModel.fromJson(response.data);
        } else if (response.data is String) {
          return MyProductResponseModel.fromRawJson(response.data);
        } else {
          return MyProductResponseModel.fromRawJson(json.encode(response.data));
        }
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } on DioException catch (dioError) {
      if (dioError.response?.data != null) {
        final data = dioError.response?.data;
        if (data is Map && data.containsKey('message')) {
          throw Exception(data['message'].toString());
        } else if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      rethrow;
    } catch (error) {
      rethrow;
    }
  }

  /// Puts a product this account bought on one of its storefronts
  /// (`published: true`, with an optional selling [price] the server checks
  /// against the administrator's range) or takes it off (`published: false`)
  /// — `PUT /my-products/{product}/websites/{website}`. Throws with the
  /// server's message (price outside the range, nothing left to sell,
  /// package limit, KYC, storefront busy…).
  Future<MyProductWebsiteResult> setOnWebsite(
    String product,
    String website, {
    required bool published,
    String? price,
  }) async {
    try {
      final response = await putHttp(EndPoints.myProductWebsite(product, website), {
        'published': published,
        if (published && price != null && price.trim().isNotEmpty) 'price': price.trim(),
      });
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      return MyProductWebsiteResult.fromJson(
        data is Map<String, dynamic> ? data : const {},
        website: website,
        published: published,
      );
    } on DioException catch (dioError) {
      throw Exception(_messageFor(dioError.response?.statusCode, dioError.response?.data));
    }
  }

  /// The first field error, else the message, else a plain fallback.
  static String _messageFor(int? statusCode, Object? data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        final text = first is List && first.isNotEmpty ? first.first.toString() : first?.toString();
        if (text != null && text.isNotEmpty) return text;
      }
      final message = data['message']?.toString();
      if (message != null && message.isNotEmpty) return message;
    }
    return switch (statusCode) {
      403 => 'You may not manage this website.',
      404 => 'This website or product is not yours to use.',
      null => 'Could not reach the server. Check your connection and try again.',
      _ => 'Something went wrong. Please try again.',
    };
  }
}
