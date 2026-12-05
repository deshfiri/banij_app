import '../../auth/model/response_model.dart';
import 'supplier_api_helpers.dart';
import 'supplier_endpoints.dart';

/// Reads only the supplier dashboard needs: the profile and list totals.
/// Wallet, stock, offers, payables and listings have their own APIs.
final class SupplierDashboardApi {
  static final SupplierDashboardApi _singleton = SupplierDashboardApi._internal();
  SupplierDashboardApi._internal();
  static SupplierDashboardApi get instance => _singleton;

  /// `GET /supplier/auth/me`.
  Future<SupplierAccountModel> fetchProfile() async {
    final json = await supplierGetJson(SupplierEndPoints.me());
    final body = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    return SupplierAccountModel.fromJson(body);
  }

  /// `meta.total` of a paginated supplier list (first page only).
  Future<int?> fetchTotal(String path) async {
    final meta = (await supplierGetJson(path))['meta'];
    final total = meta is Map ? meta['total'] : null;
    return total is num ? total.toInt() : int.tryParse(total?.toString() ?? '');
  }
}
