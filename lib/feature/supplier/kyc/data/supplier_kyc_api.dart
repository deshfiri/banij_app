import '../model/supplier_kyc_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

/// The supplier's KYC round (supplier bearer token).
final class SupplierKycApi {
  static final SupplierKycApi _singleton = SupplierKycApi._internal();
  SupplierKycApi._internal();
  static SupplierKycApi get instance => _singleton;

  /// `GET /supplier/kyc`: the round (opened if there was none), what is
  /// asked, what has been given, and earlier rounds with their decisions.
  Future<SupplierKycData> fetchKyc() async => SupplierKycData.fromJson(await supplierGetJson(SupplierEndPoints.kyc()));
}
