import '../../dashboard/model/supplier_dashboard_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierWalletApi {
  static final SupplierWalletApi _singleton = SupplierWalletApi._internal();
  SupplierWalletApi._internal();
  static SupplierWalletApi get instance => _singleton;

  /// `GET /supplier/wallet`: balances, payable totals and the latest entries.
  Future<SupplierWalletModel> fetchWallet() async =>
      SupplierWalletModel.fromJson(await supplierGetJson(SupplierEndPoints.wallet()));

  /// `GET /supplier/wallet/transactions`: the statement.
  Future<SupplierWalletModel> fetchWalletTransactions() async {
    final json = await supplierGetJson(SupplierEndPoints.walletTransactions());
    final body = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    return SupplierWalletModel.fromJson({
      'wallet': body['wallet'],
      'payable_totals': body['payable_totals'],
      'recent_entries': body['recent_entries'] ?? body['transactions'] ?? body['data'] ?? const [],
    });
  }
}
