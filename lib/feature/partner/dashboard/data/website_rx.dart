import 'package:rxdart/rxdart.dart';

import '../../../../constants/app_constants.dart';
import '../../../../helpers/di.dart';
import '../../../../networks/rx_base.dart';
import '../model/website_model.dart';
import 'website_api.dart';

final class WebsiteRx extends RxResponseInt<MyWebsitesResponseModel> {
  final WebsiteApi _api = WebsiteApi.instance;

  WebsiteRx()
      : super(
          empty: MyWebsitesResponseModel(data: [], allocations: []),
          dataFetcher: BehaviorSubject<MyWebsitesResponseModel>(),
        );

  ValueStream get getWebsiteData => dataFetcher.stream;

  Future<MyWebsitesResponseModel> fetchWebsites() async {
    try {
      MyWebsitesResponseModel data = await _api.getWebsites();
      final firstFromData = (data.data ?? []).where((w) => w.id != null && w.id!.isNotEmpty).firstOrNull?.id;
      final firstFromAlloc = (data.allocations ?? []).where((a) => a.website?.id != null && a.website!.id!.isNotEmpty).firstOrNull?.website?.id;
      final websiteId = firstFromData ?? firstFromAlloc ?? '01M9ABT08WPMBC2YNQZAVB4ZGA';
      appData.write(kKeyPartnerWebsiteId, websiteId);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  static String get savedWebsiteId =>
      appData.read<String>(kKeyPartnerWebsiteId) ?? '01M9ABT08WPMBC2YNQZAVB4ZGA';
}
