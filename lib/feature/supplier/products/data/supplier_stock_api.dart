import '../../../../networks/dio/dio.dart';
import '../../dashboard/model/supplier_dashboard_model.dart';
import '../model/supplier_stock_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierStockApi {
  static final SupplierStockApi _singleton = SupplierStockApi._internal();
  SupplierStockApi._internal();
  static SupplierStockApi get instance => _singleton;

  /// `GET /supplier/stock`: units and offers in stock.
  Future<SupplierStockSummary> fetchStock() async =>
      SupplierStockSummary.fromJson(await supplierGetJson(SupplierEndPoints.stock()));

  /// `GET /supplier/stock`: every offer with its stock and recent updates.
  Future<List<SupplierStockOfferModel>> fetchStockOffers() async {
    final json = await supplierGetJson(SupplierEndPoints.stock());
    final data = json['data'];
    if (data is! List) {
      throw const FormatException('Supplier stock response has no data list.');
    }
    final offers = <SupplierStockOfferModel>[];
    for (final row in data) {
      if (row is! Map) {
        throw const FormatException('Supplier stock response contains an invalid offer.');
      }
      offers.add(SupplierStockOfferModel.fromJson(Map<String, dynamic>.from(row)));
    }
    return offers;
  }

  /// `POST /supplier/offers/{offer}/stock-updates`.
  Future<void> submitStockUpdate({required String offerId, required int quantity, String? note}) async {
    final response = await postHttp(SupplierEndPoints.stockUpdates(offerId), {
      'quantity': quantity,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
    supplierEnsureSuccess(response);
  }
}
