import '../../../shared/auth/model/response_model.dart';
import '../model/supplier_dashboard_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

/// Reads only the supplier dashboard needs: its summary and the profile.
/// Wallet, stock, offers, payables and listings have their own APIs.
final class SupplierDashboardApi {
  static final SupplierDashboardApi _singleton = SupplierDashboardApi._internal();
  SupplierDashboardApi._internal();
  static SupplierDashboardApi get instance => _singleton;

  /// `GET /supplier/dashboard`: status and, for an operational supplier,
  /// listing, offer, stock, withdrawal, payable and wallet figures.
  Future<SupplierDashboardSummary> fetchDashboard() async =>
      SupplierDashboardSummary.fromJson(await supplierGetJson(SupplierEndPoints.dashboard()));

  /// `GET /supplier/auth/me`.
  Future<SupplierAccountModel> fetchProfile() async {
    final json = await supplierGetJson(SupplierEndPoints.me());
    final body = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    return SupplierAccountModel.fromJson(body);
  }
}
