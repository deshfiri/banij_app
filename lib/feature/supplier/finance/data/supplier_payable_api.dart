import '../model/supplier_payable_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierPayableApi {
  static final SupplierPayableApi _singleton = SupplierPayableApi._internal();
  SupplierPayableApi._internal();
  static SupplierPayableApi get instance => _singleton;

  /// `GET /supplier/payables`: one page, optionally of one [status].
  Future<SupplierPayablesPageModel> fetchPayables({String? status, int? page}) async =>
      SupplierPayablesPageModel.fromJson(await supplierGetJson(SupplierEndPoints.payables(status: status, page: page)));

  /// `GET /supplier/payables/{payable}`: one payable with its reversals and
  /// history.
  Future<SupplierPayableModel> fetchPayable(String id) async {
    final json = await supplierGetJson(SupplierEndPoints.payable(id));
    final data = json['data'];
    final payable = data is Map ? Map<String, dynamic>.from(data) : json;
    return SupplierPayableModel.fromJson(payable);
  }
}
