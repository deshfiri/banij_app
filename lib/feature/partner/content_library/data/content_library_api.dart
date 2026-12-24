import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/content_detail_model.dart';
import '../model/content_library_response_model.dart';

final class ContentLibraryApi {
  static final ContentLibraryApi _singleton = ContentLibraryApi._internal();
  ContentLibraryApi._internal();
  static ContentLibraryApi get instance => _singleton;

  Future<ContentLibraryResponseModel> getContentLibrary() async {
    try {
      Response response = await getHttp(EndPoints.contentLibrary());

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic> || response.data is List) {
          return ContentLibraryResponseModel.fromJson(response.data);
        } else if (response.data is String) {
          return ContentLibraryResponseModel.fromJson(json.decode(response.data));
        } else {
          return ContentLibraryResponseModel.fromJson(json.decode(json.encode(response.data)));
        }
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } on DioException catch (dioError) {
      if (dioError.response?.data != null) {
        final data = dioError.response?.data;
        if (data is Map && data.containsKey('message')) {
          throw Exception(data['message'].toString());
        }
      }
      rethrow;
    } catch (error) {
      rethrow;
    }
  }

  Future<ContentDetailResponseModel> getContentDetail(String slug) async {
    try {
      Response response = await getHttp(EndPoints.contentLibraryDetail(slug));

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic> || response.data is List) {
          return ContentDetailResponseModel.fromJson(response.data);
        } else if (response.data is String) {
          return ContentDetailResponseModel.fromJson(json.decode(response.data));
        } else {
          return ContentDetailResponseModel.fromJson(json.decode(json.encode(response.data)));
        }
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } on DioException catch (dioError) {
      if (dioError.response?.data != null) {
        final data = dioError.response?.data;
        if (data is Map && data.containsKey('message')) {
          throw Exception(data['message'].toString());
        }
      }
      rethrow;
    } catch (error) {
      rethrow;
    }
  }
}
