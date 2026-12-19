import '../model/supplier_offer_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierOfferApi {
  static final SupplierOfferApi _singleton = SupplierOfferApi._internal();
  SupplierOfferApi._internal();
  static SupplierOfferApi get instance => _singleton;

  /// `GET /supplier/offers`: one page of the supplier's offers.
  Future<SupplierOfferPageModel> fetchOffers({int? page}) async =>
      SupplierOfferPageModel.fromJson(await supplierGetJson(SupplierEndPoints.offers(page: page)));

  /// `GET /supplier/offers/{offer}`.
  Future<SupplierOfferModel> fetchOffer(String id) async {
    final json = await supplierGetJson(SupplierEndPoints.offer(id));
    final data = json['data'];
    return SupplierOfferModel.fromJson(data is Map ? Map<String, dynamic>.from(data) : json);
  }
}
