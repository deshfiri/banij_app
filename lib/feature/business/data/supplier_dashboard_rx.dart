import 'dart:developer';

import 'package:rxdart/rxdart.dart';

import '../../../networks/rx_base.dart';
import '../model/supplier_dashboard_model.dart';
import 'supplier_dashboard_api.dart';
import 'supplier_endpoints.dart';
import 'supplier_stock_api.dart';
import 'supplier_wallet_api.dart';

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

  /// Profile and wallet in parallel, then (approved suppliers only) the
  /// listing, offer and stock figures. Only the profile is required: a
  /// failed wallet or figure leaves that part empty instead of failing the
  /// whole dashboard.
  Future<SupplierDashboardData> fetchDashboard() async {
    try {
      final walletRequest = _orNull(_walletApi.fetchWallet());
      final profile = await _api.fetchProfile();
      final counts = profile.isOperational ? await _fetchCounts() : SupplierActivityCounts.none;

      final data = SupplierDashboardData(profile: profile, wallet: await walletRequest, counts: counts);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  Future<SupplierActivityCounts> _fetchCounts() async {
    Future<int?> listings(String status) =>
        _orNull<int?>(_api.fetchTotal(SupplierEndPoints.listings(status: status)));
    final stockRequest = _orNull(_stockApi.fetchStock());
    final totals = await Future.wait([
      listings('approved'),
      listings('partially_approved'),
      listings('submitted'),
      listings('under_review'),
      _orNull<int?>(_api.fetchTotal(SupplierEndPoints.offers())),
    ]);
    return SupplierActivityCounts(
      activeListings: _sum(totals[0], totals[1]),
      listingsInReview: _sum(totals[2], totals[3]),
      offers: totals[4],
      stock: await stockRequest,
    );
  }

  /// Null unless both are known.
  static int? _sum(int? a, int? b) => a == null || b == null ? null : a + b;

  static Future<T?> _orNull<T>(Future<T> request) async {
    try {
      return await request;
    } catch (error) {
      log('Supplier dashboard request failed: $error');
      return null;
    }
  }
}
