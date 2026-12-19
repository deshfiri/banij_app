import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_profile_model.dart';
import 'supplier_profile_api.dart';

final class SupplierProfileRx extends RxResponseInt<SupplierProfileModel> {
  static final SupplierProfileRx _singleton = SupplierProfileRx._internal();
  final SupplierProfileApi _api = SupplierProfileApi.instance;

  SupplierProfileRx._internal()
    : super(empty: const SupplierProfileModel(), dataFetcher: BehaviorSubject<SupplierProfileModel>());
  static SupplierProfileRx get instance => _singleton;

  ValueStream<SupplierProfileModel> get profileData => dataFetcher.stream;

  Future<SupplierProfileModel>? _inFlight;

  /// A real profile is on the stream (not the empty one after sign-out).
  bool get isLoaded => profileData.hasValue && !identical(profileData.value, empty);

  /// The profile on the stream, or one fetch shared by every caller that
  /// asks while it runs.
  Future<SupplierProfileModel> ensureProfile() {
    if (isLoaded) return Future.value(profileData.value);
    return _inFlight ??= fetchProfile().whenComplete(() => _inFlight = null);
  }

  /// Forgets the profile (sign-out), so the next supplier's is loaded.
  void reset() => clean();

  /// The business details on file (`GET /supplier/profile`).
  Future<SupplierProfileModel> fetchProfile() async {
    try {
      final data = await _api.fetchProfile();
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// Saves the editable details (`PATCH /supplier/profile`) and puts the
  /// answer on the stream, so open screens show it.
  Future<SupplierProfileModel> updateProfile({
    required String contactPersonName,
    required String businessAddress,
    required String locale,
  }) async {
    final data = await rxRequest(
      'Supplier profile update',
      () => _api.updateProfile(contactPersonName: contactPersonName, businessAddress: businessAddress, locale: locale),
    );
    return handleSuccessWithReturn(data);
  }
}
