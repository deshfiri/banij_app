import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../networks/dio/dio.dart';
import '../model/supplier_listing_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierListingApi {
  static final SupplierListingApi _singleton = SupplierListingApi._internal();
  SupplierListingApi._internal();
  static SupplierListingApi get instance => _singleton;

  /// `GET /supplier/listings`, optionally of one [status].
  Future<List<SupplierListingModel>> fetchListings({String? status}) async {
    final json = await supplierGetJson(SupplierEndPoints.listings(status: status));
    final body = json['data'];
    final list = body is List
        ? body
        : body is Map
        ? (body['data'] is List ? body['data'] as List : const [])
        : const [];
    return list
        .whereType<Map>()
        .map((item) => SupplierListingModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  /// `GET /supplier/listings/{listing}`.
  Future<SupplierListingModel> fetchListing(String listing) async {
    final json = await supplierGetJson(SupplierEndPoints.listing(listing));
    final data = json['data'];
    final row = data is Map ? Map<String, dynamic>.from(data.map((key, value) => MapEntry(key.toString(), value))) : json;
    return SupplierListingModel.fromJson(row);
  }

  /// `POST /supplier/listings`: a new listing request.
  Future<SupplierListingModel> createListing(Map<String, dynamic> payload) async {
    final Response response = await postHttp(SupplierEndPoints.listings(), payload);
    supplierEnsureSuccess(response);
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    final body = json is Map && json['data'] is Map
        ? Map<String, dynamic>.from((json['data'] as Map).map((key, value) => MapEntry(key.toString(), value)))
        : json is Map
        ? Map<String, dynamic>.from(json)
        : payload;
    final row = body['listing'] is Map ? Map<String, dynamic>.from(body['listing'] as Map) : body;
    return SupplierListingModel.fromJson(row);
  }

  /// `PATCH /supplier/listings/{listing}`: edits a draft.
  Future<SupplierListingModel> updateListing(String listing, Map<String, dynamic> payload) async {
    final Response response = await patchHttp(SupplierEndPoints.listing(listing), payload);
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    final body = json is Map && json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json is Map
        ? Map<String, dynamic>.from(json)
        : payload;
    return SupplierListingModel.fromJson(body);
  }

  /// `POST /supplier/listings/{listing}/submission`: sends a draft for review.
  Future<SupplierListingModel> submitListing(String listing) async {
    final Response response = await postHttp(SupplierEndPoints.submitListing(listing));
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    final body = json is Map
        ? Map<String, dynamic>.from(json.map((key, value) => MapEntry(key.toString(), value)))
        : const <String, dynamic>{};
    return SupplierListingModel.fromJson(body);
  }

  /// `POST /supplier/listings/{listing}/archive`.
  Future<void> archiveListing(String listing) async {
    final Response response = await postHttp(SupplierEndPoints.archiveListing(listing));
    supplierEnsureSuccess(response);
  }
}
