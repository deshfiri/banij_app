import '../../../../../networks/api_access.dart';
import '../../../../shared/address/model/address_model.dart';
import '../../../../shared/address/presentation/controllers/addresses_controller.dart';

/// Supplier › Addresses: the same list state as [AddressesController],
/// loaded from `GET /supplier/addresses`.
class SupplierAddressesController extends AddressesController {
  @override
  Future<AddressResponseModel> fetchAddresses() => supplierAddressRxObj.fetchAddresses();
}
