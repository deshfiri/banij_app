import 'package:flutter/foundation.dart';

import '../../../../../networks/api_access.dart';
import '../../model/address_model.dart';

/// State of the Addresses screen: the account's saved addresses.
class AddressesController extends ChangeNotifier {
  AddressResponseModel? _response;
  bool isLoading = true;

  bool _disposed = false;

  /// Default address first, then the API order.
  List<AddressItemModel> get addresses => [...?_response?.data]
    ..sort(
      (a, b) => (b.isDefault == true ? 1 : 0) - (a.isDefault == true ? 1 : 0),
    );

  /// Loads the addresses. [showLoader] is false for pull-to-refresh, which
  /// keeps the list.
  Future<void> refresh({bool showLoader = true}) async {
    if (showLoader) {
      isLoading = true;
      _notify();
    }
    try {
      final res = await fetchAddresses();
      if (!_disposed) {
        _response = res;
        isLoading = false;
        _notify();
      }
    } catch (_) {
      if (!_disposed) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// The addresses through the Rx (`GET /addresses`).
  @protected
  Future<AddressResponseModel> fetchAddresses() => addressRxObj.fetchAddresses();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
