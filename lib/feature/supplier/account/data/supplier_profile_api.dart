import 'dart:convert';

import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';
import '../model/supplier_profile_model.dart';

/// The supplier's business profile (supplier bearer token).
final class SupplierProfileApi {
  static final SupplierProfileApi _singleton = SupplierProfileApi._internal();
  SupplierProfileApi._internal();
  static SupplierProfileApi get instance => _singleton;

  /// `GET /supplier/profile`: the business details on file.
  Future<SupplierProfileModel> fetchProfile() async =>
      SupplierProfileModel.fromJson(await supplierGetJson(SupplierEndPoints.profile()));

  /// `PATCH /supplier/profile`: changes the contact person, business
  /// address and preferred language (`en` or `bn`); answers with the
  /// updated profile.
  Future<SupplierProfileModel> updateProfile({
    required String contactPersonName,
    required String businessAddress,
    required String locale,
  }) async {
    final response = await supplierPatch(SupplierEndPoints.profile(), {
      'contact_person_name': contactPersonName,
      'business_address': businessAddress,
      'locale': locale,
    });
    final data = response.data is String ? jsonDecode(response.data as String) : response.data;
    return SupplierProfileModel.fromJson(data is Map ? Map<String, dynamic>.from(data) : const {});
  }
}
