import 'package:dio/dio.dart';

import '../../../shared/address/model/address_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

/// The supplier's addresses (supplier bearer token). The answer has the
/// same shape as the partner one, so it reads into [AddressResponseModel].
final class SupplierAddressApi {
  static final SupplierAddressApi _singleton = SupplierAddressApi._internal();
  SupplierAddressApi._internal();
  static SupplierAddressApi get instance => _singleton;

  /// `GET /supplier/addresses`: the addresses, default first, and the
  /// `types` the supplier may save.
  Future<AddressResponseModel> fetchAddresses() async =>
      AddressResponseModel.fromJson(await supplierGetJson(SupplierEndPoints.addresses()));

  /// `POST /supplier/addresses`: saves a new address.
  Future<Response> createAddress(Map<String, dynamic> body) => supplierPost(SupplierEndPoints.addresses(), body);

  /// `PUT /supplier/addresses/{address}`: replaces one of the supplier's
  /// addresses.
  Future<Response> updateAddress(String id, Map<String, dynamic> body) =>
      supplierPut(SupplierEndPoints.address(id), body);
}
