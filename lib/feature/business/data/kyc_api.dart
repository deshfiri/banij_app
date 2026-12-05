import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../networks/dio/dio.dart';
import '../../../networks/endpoints.dart';
import '../../../networks/exception_handler/data_source.dart';
import '../model/kyc_detail_model.dart';
import '../model/kyc_model.dart';

final class KycApi {
  static final KycApi _singleton = KycApi._internal();
  KycApi._internal();
  static KycApi get instance => _singleton;

  Future<KycResponseModel> getKycRequirements() async {
    return KycResponseModel(
      data: KycDataModel(
        submission: KycSubmissionModel(statusLabel: 'Draft', isEditable: true),
        requirements: [
          KycRequirementModel(
            key: 'national_id',
            name: 'National ID',
            instructions: 'Both sides, in colour, with all four corners visible.',
            isRequired: true,
            requiresFile: true,
          ),
          KycRequirementModel(
            key: 'proof_of_address',
            name: 'Proof of address',
            instructions: 'A utility bill or bank statement from the last three months.',
            isRequired: true,
            requiresFile: true,
          ),
          KycRequirementModel(
            key: 'trade_licence',
            name: 'Trade licence',
            instructions: 'Current year, issued by your city corporation.',
            isRequired: true,
            requiresFile: true,
          ),
          KycRequirementModel(
            key: 'tin',
            name: 'Tax identification number',
            instructions: 'The TIN on your certificate, digits only.',
            isRequired: false,
            requiresValue: true,
            valueLabel: 'TIN',
          ),
        ],
      ),
    );
  }

  Future<Response> submitDocument({
    required String documentType,
    dynamic fileBytesOrPath,
    String? fileName,
    String? value,
  }) async {
    try {
      Map<String, dynamic> mapData = {
        "document_type": documentType,
        if (value != null && value.isNotEmpty) "value": value,
      };

      if (fileBytesOrPath != null) {
        if (fileBytesOrPath is String && fileBytesOrPath.isNotEmpty) {
          mapData["file"] = await MultipartFile.fromFile(
            fileBytesOrPath,
            filename: fileName ?? 'document.png',
          );
        } else if (fileBytesOrPath is List<int>) {
          mapData["file"] = MultipartFile.fromBytes(
            fileBytesOrPath,
            filename: fileName ?? 'document.png',
          );
        }
      }

      FormData formData = FormData.fromMap(mapData);

      Response response = await postHttp(EndPoints.submitDocKyc(), formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response;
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

  /// Sends the completed round to the review team (`POST /kyc/submit`).
  /// [confirm]: the applicant confirmed what they gave is theirs and
  /// complete (required on a batch round). A round with something missing
  /// is a `422` whose message says what.
  Future<Response> submitForReview({bool confirm = true}) async {
    try {
      final response = await postHttp(EndPoints.submitKycForReview(), {'confirm': confirm});
      if (response.statusCode == 200 || response.statusCode == 201) return response;
      throw DataSource.DEFAULT.getFailure();
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      if (data is Map) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          throw Exception(first is List && first.isNotEmpty ? first.first.toString() : first.toString());
        }
        if (data.containsKey('message')) throw Exception(data['message'].toString());
        if (data.containsKey('error')) throw Exception(data['error'].toString());
      }
      rethrow;
    }
  }

  /// `GET /kyc`: the account's KYC round (draft, with a reviewer, or sent
  /// back) — used to tell whether KYC has already been handed in.
  Future<KycResponseModel> fetchRound() async {
    final response = await getHttp(EndPoints.kycForm());
    final data = response.data;
    if (data is Map<String, dynamic>) return KycResponseModel.fromJson(data);
    if (data is String && data.isNotEmpty) return KycResponseModel.fromRawJson(data);
    return KycResponseModel();
  }

  /// `GET /kyc` read for the Application & KYC details screen: status,
  /// reviewer feedback and the documents supplied.
  Future<KycDetailModel> fetchDetail() async {
    final response = await getHttp(EndPoints.kycForm());
    final data = response.data;
    final json = data is String && data.isNotEmpty ? jsonDecode(data) : data;
    if (json is Map) return KycDetailModel.fromJson(Map<String, dynamic>.from(json));
    throw const FormatException('The KYC response is not an object.');
  }
}
