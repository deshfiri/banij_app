import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../networks/dio/dio.dart';
import 'supplier_endpoints.dart';
import '../../../networks/exception_handler/data_source.dart';
import '../../auth/model/response_model.dart';
import '../model/supplier_dashboard_model.dart';
import '../model/supplier_offer_model.dart';
import '../model/supplier_payable_model.dart';
import '../model/supplier_listing_model.dart';
import '../model/supplier_stock_model.dart';

final class SupplierDashboardApi {
  static final SupplierDashboardApi _singleton =
      SupplierDashboardApi._internal();
  SupplierDashboardApi._internal();
  static SupplierDashboardApi get instance => _singleton;

  Future<SupplierAccountModel> fetchProfile() async {
    final json = await _getJson(SupplierEndPoints.me());
    final body = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    return SupplierAccountModel.fromJson(body);
  }

  Future<SupplierWalletModel> fetchWallet() async =>
      SupplierWalletModel.fromJson(await _getJson(SupplierEndPoints.wallet()));

  Future<SupplierWalletModel> fetchWalletTransactions() async {
    final json = await _getJson(SupplierEndPoints.walletTransactions());
    final body = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    return SupplierWalletModel.fromJson({
      'wallet': body['wallet'],
      'payable_totals': body['payable_totals'],
      'recent_entries':
          body['recent_entries'] ??
          body['transactions'] ??
          body['data'] ??
          const [],
    });
  }

  /// `GET /supplier/stock`: units and offers in stock.
  Future<SupplierStockSummary> fetchStock() async =>
      SupplierStockSummary.fromJson(await _getJson(SupplierEndPoints.stock()));

  Future<List<SupplierStockOfferModel>> fetchStockOffers() async {
    final json = await _getJson(SupplierEndPoints.stock());
    final data = json['data'];
    if (data is! List) {
      throw const FormatException('Supplier stock response has no data list.');
    }
    final offers = <SupplierStockOfferModel>[];
    for (final row in data) {
      if (row is! Map) {
        throw const FormatException(
          'Supplier stock response contains an invalid offer.',
        );
      }
      offers.add(
        SupplierStockOfferModel.fromJson(Map<String, dynamic>.from(row)),
      );
    }
    return offers;
  }

  Future<void> submitStockUpdate({
    required String offerId,
    required int quantity,
    String? note,
  }) async {
    final response = await postHttp(SupplierEndPoints.stockUpdates(offerId), {
      'quantity': quantity,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw DataSource.DEFAULT.getFailure();
    }
  }

  Future<List<SupplierListingModel>> fetchListings({String? status}) async {
    final json = await _getJson(SupplierEndPoints.listings(status: status));
    final body = json['data'];
    final list = body is List
        ? body
        : body is Map
        ? (body['data'] is List ? body['data'] as List : const [])
        : const [];
    return list
        .whereType<Map>()
        .map(
          (item) =>
              SupplierListingModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
  }

  Future<SupplierOfferPageModel> fetchOffers({int? page}) async =>
      SupplierOfferPageModel.fromJson(
        await _getJson(SupplierEndPoints.offers(page: page)),
      );

  Future<SupplierOfferModel> fetchOffer(String id) async {
    final json = await _getJson(SupplierEndPoints.offer(id));
    final data = json['data'];
    return SupplierOfferModel.fromJson(
      data is Map ? Map<String, dynamic>.from(data) : json,
    );
  }

  Future<SupplierPayablesPageModel> fetchPayables({
    String? status,
    int? page,
  }) async => SupplierPayablesPageModel.fromJson(
    await _getJson(SupplierEndPoints.payables(status: status, page: page)),
  );

  Future<SupplierPayableModel> fetchPayable(String id) async {
    final json = await _getJson(SupplierEndPoints.payable(id));
    final data = json['data'];
    final payable = data is Map ? Map<String, dynamic>.from(data) : json;
    return SupplierPayableModel.fromJson(payable);
  }

  Future<SupplierListingModel> createListing(
    Map<String, dynamic> payload,
  ) async {
    final Response response = await postHttp(
      SupplierEndPoints.listings(),
      payload,
    );
    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw DataSource.DEFAULT.getFailure();
    }
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    final body = json is Map && json['data'] is Map
        ? Map<String, dynamic>.from(
            (json['data'] as Map).map(
              (key, value) => MapEntry(key.toString(), value),
            ),
          )
        : json is Map
        ? Map<String, dynamic>.from(json)
        : payload;
    final row = body['listing'] is Map
        ? Map<String, dynamic>.from(body['listing'] as Map)
        : body;
    return SupplierListingModel.fromJson(row);
  }

  Future<SupplierListingModel> fetchListing(String listing) async {
    final json = await _getJson(SupplierEndPoints.listing(listing));
    final data = json['data'];
    final row = data is Map
        ? Map<String, dynamic>.from(
            data.map((key, value) => MapEntry(key.toString(), value)),
          )
        : json;
    return SupplierListingModel.fromJson(row);
  }

  Future<SupplierListingModel> updateListing(
    String listing,
    Map<String, dynamic> payload,
  ) async {
    final Response response = await patchHttp(
      SupplierEndPoints.listing(listing),
      payload,
    );
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    final body = json is Map && json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json is Map
        ? Map<String, dynamic>.from(json)
        : payload;
    return SupplierListingModel.fromJson(body);
  }

  Future<SupplierListingModel> submitListing(String listing) async {
    final Response response = await postHttp(
      SupplierEndPoints.submitListing(listing),
    );
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    final body = json is Map
        ? Map<String, dynamic>.from(
            json.map((key, value) => MapEntry(key.toString(), value)),
          )
        : const <String, dynamic>{};
    return SupplierListingModel.fromJson(body);
  }

  Future<void> archiveListing(String listing) async {
    final Response response = await postHttp(
      SupplierEndPoints.archiveListing(listing),
    );
    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw DataSource.DEFAULT.getFailure();
    }
  }

  /// `meta.total` of a paginated supplier list (first page only).
  Future<int?> fetchTotal(String path) async {
    final meta = (await _getJson(path))['meta'];
    final total = meta is Map ? meta['total'] : null;
    return total is num ? total.toInt() : int.tryParse(total?.toString() ?? '');
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    try {
      final Response response = await getHttp(path);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is String
            ? json.decode(response.data as String)
            : response.data;
        if (data is Map) return Map<String, dynamic>.from(data);
      }
      throw DataSource.DEFAULT.getFailure();
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      if (data is Map && data.containsKey('message')) {
        throw Exception(data['message'].toString());
      } else if (data is Map && data.containsKey('error')) {
        throw Exception(data['error'].toString());
      }
      rethrow;
    }
  }
}
