import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_allocation_model.dart';
import 'supplier_allocation_api.dart';

final class SupplierAllocationRx extends RxResponseInt<SupplierAllocationPageModel> {
  static final SupplierAllocationRx _singleton = SupplierAllocationRx._internal();
  final SupplierAllocationApi _api = SupplierAllocationApi.instance;

  SupplierAllocationRx._internal()
      : super(
          empty: const SupplierAllocationPageModel(),
          dataFetcher: BehaviorSubject<SupplierAllocationPageModel>(),
        );
  static SupplierAllocationRx get instance => _singleton;

  ValueStream<SupplierAllocationPageModel> get allocationsData => dataFetcher.stream;

  /// One page of allocated order lines (`GET /supplier/allocations`).
  Future<SupplierAllocationPageModel> fetchAllocations({int page = 1}) async {
    try {
      final data = await _api.fetchAllocations(page: page);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// One allocated line (`GET /supplier/allocations/{item}`). Kept off the
  /// list stream.
  Future<SupplierAllocationModel> fetchAllocation(String item) =>
      rxRequest('Allocation detail request', () => _api.fetchAllocation(item));
}
