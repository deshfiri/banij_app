import 'dart:developer';

import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../model/supplier_dashboard_model.dart';
import 'supplier_dashboard_api.dart';
import '../../products/data/supplier_stock_api.dart';
import '../../finance/data/supplier_wallet_api.dart';

final class SupplierDashboardRx extends RxResponseInt<SupplierDashboardData?> {
  static final SupplierDashboardRx _singleton = SupplierDashboardRx._internal();
  final SupplierDashboardApi _api = SupplierDashboardApi.instance;
  final SupplierWalletApi _walletApi = SupplierWalletApi.instance;
  final SupplierStockApi _stockApi = SupplierStockApi.instance;

  SupplierDashboardRx._internal()
      : super(
          empty: null,
          dataFetcher: BehaviorSubject<SupplierDashboardData?>(),
        );
  static SupplierDashboardRx get instance => _singleton;

  ValueStream<SupplierDashboardData?> get dashboardData => dataFetcher.stream;

  /// `GET /supplier/dashboard` with the profile and wallet in parallel,
  /// then (operational suppliers only) the stock list. Only the dashboard
  /// summary is required: a failed profile, wallet or stock request leaves
  /// that part empty instead of failing the whole dashboard.
  Future<SupplierDashboardData> fetchDashboard() async {
    try {
      final profileRequest = _orNull(_api.fetchProfile());
      final walletRequest = _orNull(_walletApi.fetchWallet());
      final summary = await _api.fetchDashboard();
      final stock = summary.isOperational ? await _orNull(_stockApi.fetchStock()) : null;

      final data = SupplierDashboardData(
        summary: summary,
        profile: await profileRequest,
        wallet: await walletRequest,
        stock: stock,
      );
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  static Future<T?> _orNull<T>(Future<T> request) async {
    try {
      return await request;
    } catch (error) {
      log('Supplier dashboard request failed: $error');
      return null;
    }
  }
}
