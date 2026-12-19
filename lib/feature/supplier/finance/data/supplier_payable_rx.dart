import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_payable_model.dart';
import 'supplier_payable_api.dart';

final class SupplierPayableRx extends RxResponseInt<SupplierPayablesPageModel> {
  static final SupplierPayableRx _singleton = SupplierPayableRx._internal();
  final SupplierPayableApi _api = SupplierPayableApi.instance;

  SupplierPayableRx._internal()
      : super(
          empty: const SupplierPayablesPageModel(),
          dataFetcher: BehaviorSubject<SupplierPayablesPageModel>(),
        );
  static SupplierPayableRx get instance => _singleton;

  ValueStream<SupplierPayablesPageModel> get payablesData => dataFetcher.stream;

  /// One page of payables (`GET /supplier/payables`).
  Future<SupplierPayablesPageModel> fetchPayables({String? status, int? page}) async {
    try {
      final data = await _api.fetchPayables(status: status, page: page);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// One payable (`GET /supplier/payables/{payable}`). Kept off the list
  /// stream.
  Future<SupplierPayableModel> fetchPayable(String id) =>
      rxRequest('Supplier payable request', () => _api.fetchPayable(id));
}
