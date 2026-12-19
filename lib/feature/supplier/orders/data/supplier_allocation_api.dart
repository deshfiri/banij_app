import '../model/supplier_allocation_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

final class SupplierAllocationApi {
  static final SupplierAllocationApi _singleton = SupplierAllocationApi._internal();
  SupplierAllocationApi._internal();
  static SupplierAllocationApi get instance => _singleton;

  /// `GET /supplier/allocations`: one page (20 lines) of the order lines
  /// allocated to the supplier, newest first, each with its rate and payable.
  Future<SupplierAllocationPageModel> fetchAllocations({int page = 1}) async =>
      SupplierAllocationPageModel.fromJson(await supplierGetJson(SupplierEndPoints.allocations(page: page)));

  /// `GET /supplier/allocations/{item}`: one line with the reversals on its
  /// payable. `404` for another supplier's line.
  Future<SupplierAllocationModel> fetchAllocation(String item) async =>
      SupplierAllocationModel.fromJson(await supplierGetJson(SupplierEndPoints.allocation(item)));
}
