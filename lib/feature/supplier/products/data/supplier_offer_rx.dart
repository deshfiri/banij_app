import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_offer_model.dart';
import 'supplier_offer_api.dart';

final class SupplierOfferRx extends RxResponseInt<SupplierOfferPageModel> {
  static final SupplierOfferRx _singleton = SupplierOfferRx._internal();
  final SupplierOfferApi _api = SupplierOfferApi.instance;

  SupplierOfferRx._internal()
      : super(
          empty: const SupplierOfferPageModel(),
          dataFetcher: BehaviorSubject<SupplierOfferPageModel>(),
        );
  static SupplierOfferRx get instance => _singleton;

  ValueStream<SupplierOfferPageModel> get offersData => dataFetcher.stream;

  /// One page of the supplier's offers (`GET /supplier/offers`).
  Future<SupplierOfferPageModel> fetchOffers({int? page}) async {
    try {
      final data = await _api.fetchOffers(page: page);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// One offer (`GET /supplier/offers/{offer}`). Kept off the list stream.
  Future<SupplierOfferModel> fetchOffer(String id) => rxRequest('Supplier offer request', () => _api.fetchOffer(id));
}
