import 'dart:developer';

import 'package:rxdart/rxdart.dart';

import '../../../networks/endpoints.dart';
import '../../../networks/rx_base.dart';
import '../model/supplier_dashboard_model.dart';
import 'supplier_dashboard_api.dart';

final class SupplierDashboardRx extends RxResponseInt<SupplierDashboardData?> {
  final SupplierDashboardApi _api = SupplierDashboardApi.instance;

  SupplierDashboardRx()
      : super(
          empty: null,
          dataFetcher: BehaviorSubject<SupplierDashboardData?>(),
        );

  ValueStream<SupplierDashboardData?> get dashboardData => dataFetcher.stream;

  /// Profile and wallet in parallel, then (approved suppliers only) the
  /// offer, listing and fulfilment totals. Only the profile is required:
  /// a failed wallet or count leaves that part empty instead of failing
  /// the whole dashboard.
  Future<SupplierDashboardData> fetchDashboard() async {
    try {
      final walletRequest = _orNull(_api.fetchWallet());
      final profile = await _api.fetchProfile();

      var counts = const SupplierActivityCounts();
      if (profile.isOperational) {
        final totals = await Future.wait([
          _orNull(_api.fetchTotal(EndPoints.supplierOffers())),
          _orNull(_api.fetchTotal(EndPoints.supplierListings())),
          _orNull(_api.fetchTotal(EndPoints.supplierFulfilment())),
        ]);
        counts = SupplierActivityCounts(offers: totals[0], listings: totals[1], fulfilment: totals[2]);
      }

      final data = SupplierDashboardData(profile: profile, wallet: await walletRequest, counts: counts);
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
