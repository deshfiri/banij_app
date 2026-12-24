import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../model/content_detail_model.dart';
import '../model/content_library_response_model.dart';
import 'content_library_api.dart';

final class ContentLibraryRx extends RxResponseInt<ContentLibraryResponseModel> {
  final ContentLibraryApi _api = ContentLibraryApi.instance;

  ContentLibraryRx()
      : super(
          empty: const ContentLibraryResponseModel(data: [], facilityAllowed: true),
          dataFetcher: BehaviorSubject<ContentLibraryResponseModel>(),
        );

  ValueStream get getContentLibraryData => dataFetcher.stream;

  Future<ContentLibraryResponseModel> fetchContentLibrary() async {
    try {
      ContentLibraryResponseModel data = await _api.getContentLibrary();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<ContentDetailResponseModel> fetchContentDetail(String slug) async {
    try {
      return await _api.getContentDetail(slug);
    } catch (error) {
      rethrow;
    }
  }
}

final contentLibraryRxObj = ContentLibraryRx();
