import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../model/supplier_kyc_model.dart';
import 'supplier_kyc_api.dart';

final class SupplierKycRx extends RxResponseInt<SupplierKycData> {
  static final SupplierKycRx _singleton = SupplierKycRx._internal();
  final SupplierKycApi _api = SupplierKycApi.instance;

  SupplierKycRx._internal()
      : super(
          empty: const SupplierKycData(),
          dataFetcher: BehaviorSubject<SupplierKycData>(),
        );
  static SupplierKycRx get instance => _singleton;

  ValueStream<SupplierKycData> get kycData => dataFetcher.stream;

  /// The supplier's KYC round (`GET /supplier/kyc`).
  Future<SupplierKycData> fetchKyc() async {
    try {
      final data = await _api.fetchKyc();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }
}
