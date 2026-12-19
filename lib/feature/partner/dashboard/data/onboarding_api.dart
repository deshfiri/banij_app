import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';
import '../../../../networks/exception_handler/data_source.dart';
import '../model/onboarding_model.dart';

final class OnboardingApi {
  static final OnboardingApi _singleton = OnboardingApi._internal();
  OnboardingApi._internal();
  static OnboardingApi get instance => _singleton;

  Future<OnboardingResponseModel> getOnboardingStatus() async {
    try {
      Response response = await getHttp(EndPoints.onboradingActive());

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          return OnboardingResponseModel.fromJson(response.data);
        } else if (response.data is String) {
          return OnboardingResponseModel.fromRawJson(response.data);
        } else {
          return OnboardingResponseModel.fromRawJson(json.encode(response.data));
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

  /// `POST /verification/email/resend`: a fresh verification link to the
  /// signed-in person's address. False when the address is already
  /// verified (`409 email_already_verified`); throws with the API message
  /// otherwise (e.g. too many requests).
  Future<bool> resendVerificationEmail() async {
    try {
      await postHttp(EndPoints.resendVerificationEmail());
      return true;
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      if (dioError.response?.statusCode == 409 || (data is Map && data['code'] == 'email_already_verified')) return false;
      if (data is Map && data['message'] != null) throw Exception(data['message'].toString());
      rethrow;
    }
  }
}
