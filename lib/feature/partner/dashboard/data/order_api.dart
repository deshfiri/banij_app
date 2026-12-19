import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/order_model.dart';

final class OrderApi {
  static final OrderApi _singleton = OrderApi._internal();
  OrderApi._internal();
  static OrderApi get instance => _singleton;

  Future<OrderResponseModel> getOrders([String? endpoint, Map<String, dynamic>? queryParameters]) async {
    try {
      String base = endpoint ?? EndPoints.order();
      String finalEndpoint = base;
      if (queryParameters != null && queryParameters.isNotEmpty) {
        final queryString = queryParameters.entries
            .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}')
            .join('&');
        finalEndpoint = '$base?$queryString';
      }

      Response response = await getHttp(finalEndpoint);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic> || response.data is List) {
          return OrderResponseModel.fromJson(response.data);
        } else if (response.data is String) {
          return OrderResponseModel.fromRawJson(response.data);
        } else {
          return OrderResponseModel.fromRawJson(json.encode(response.data));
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

  Future<OrderItemModel> getOrderDetail(String orderId) async {
    try {
      Response response = await getHttp('/wholesale/orders/$orderId');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = response.data;
        final data = body is Map ? (body['data'] ?? body) : body;
        // `can` (pay / cancel) sits next to `data`; keep it with the order.
        if (data is Map<String, dynamic> && body is Map && body['can'] is Map && !data.containsKey('can')) {
          return OrderItemModel.fromJson({...data, 'can': body['can']});
        }
        return OrderItemModel.fromJson(data);
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> cancelStoreOrder(String orderId, {String? reason}) async {
    try {
      final body = {
        if (reason != null && reason.isNotEmpty) "reason": reason,
      };
      Response response = await postHttp('/orders/store-orders/$orderId/cancellation', body);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> exportOrders() async {
    try {
      Response response = await getHttp('/orders/export');
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
