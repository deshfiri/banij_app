import 'package:dio/dio.dart';
import 'package:rxdart/rxdart.dart';

import '../../../networks/rx_base.dart';
import '../model/kyc_detail_model.dart';
import '../model/kyc_model.dart';
import 'kyc_api.dart';

final class KycRx extends RxResponseInt<Response> {
  final KycApi _api = KycApi.instance;

  KycRx()
      : super(
          empty: Response(requestOptions: RequestOptions(path: '')),
          dataFetcher: BehaviorSubject<Response>(),
        );

  ValueStream get getKycData => dataFetcher.stream;

  Future<Response> submitDoc({
    required String documentType,
    dynamic fileBytesOrPath,
    String? fileName,
    String? value,
  }) async {
    try {
      Response data = await _api.submitDocument(
        documentType: documentType,
        fileBytesOrPath: fileBytesOrPath,
        fileName: fileName,
        value: value,
      );
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// `POST /kyc/submit`: hands the uploaded documents to the review team.
  Future<Response> submitForReview({bool confirm = true}) async {
    try {
      return handleSuccessWithReturn(await _api.submitForReview(confirm: confirm));
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// `GET /kyc`: the account's current KYC round.
  Future<KycResponseModel> fetchRound() => _api.fetchRound();

  /// `GET /kyc` for the Application & KYC details screen. Kept off the
  /// upload stream.
  Future<KycDetailModel> fetchDetail() => _api.fetchDetail();

  Future<KycResponseModel> fetchKycRequirements() async {
    try {
      KycResponseModel data = await _api.getKycRequirements();
      return data;
    } catch (error) {
      rethrow;
    }
  }
}
