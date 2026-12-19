import 'package:dio/dio.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../../../shared/address/model/address_model.dart';
import 'supplier_address_api.dart';

final class SupplierAddressRx extends RxResponseInt<AddressResponseModel> {
  static final SupplierAddressRx _singleton = SupplierAddressRx._internal();
  final SupplierAddressApi _api = SupplierAddressApi.instance;

  SupplierAddressRx._internal()
    : super(
        empty: AddressResponseModel(data: []),
        dataFetcher: BehaviorSubject<AddressResponseModel>(),
      );
  static SupplierAddressRx get instance => _singleton;

  ValueStream<AddressResponseModel> get addressData => dataFetcher.stream;

  /// The supplier's addresses (`GET /supplier/addresses`).
  Future<AddressResponseModel> fetchAddresses() async {
    try {
      final data = await _api.fetchAddresses();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// Adds an address (`POST /supplier/addresses`).
  Future<Response> createAddress(Map<String, dynamic> body) =>
      rxRequest('Supplier address create', () => _api.createAddress(body));

  /// Replaces an address (`PUT /supplier/addresses/{address}`).
  Future<Response> updateAddress(String id, Map<String, dynamic> body) =>
      rxRequest('Supplier address update', () => _api.updateAddress(id, body));
}
