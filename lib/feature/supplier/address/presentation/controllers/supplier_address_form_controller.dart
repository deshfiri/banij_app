import '../../../../../networks/api_access.dart';
import '../../../../shared/address/presentation/controllers/address_form_controller.dart';

/// Supplier add / edit address: the same form as [AddressFormController],
/// with the supplier's address types, saved through `/supplier/addresses`.
class SupplierAddressFormController extends AddressFormController {
  /// The types `POST /supplier/addresses` takes.
  static const List<String> supplierAddressTypes = ['registered', 'pickup', 'return'];

  SupplierAddressFormController({super.address}) : super(addressTypes: supplierAddressTypes);

  /// `POST /supplier/addresses` through the Rx.
  @override
  Future<dynamic> createAddress(Map<String, dynamic> body) => supplierAddressRxObj.createAddress(body);

  /// `PUT /supplier/addresses/{id}` through the Rx.
  @override
  Future<dynamic> updateAddress(String id, Map<String, dynamic> body) => supplierAddressRxObj.updateAddress(id, body);

  /// Refreshes the supplier address list (not awaited, like the partner one).
  @override
  void reloadAddresses() => supplierAddressRxObj.fetchAddresses();
}
