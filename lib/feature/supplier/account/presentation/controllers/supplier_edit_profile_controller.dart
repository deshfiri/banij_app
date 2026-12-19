import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../constants/app_constants.dart';
import '../../../../../helpers/di.dart';
import '../../../../../helpers/error_message.dart';
import '../../../../../helpers/toast.dart';
import '../../../../../networks/api_access.dart';
import '../../../../shared/account/presentation/controllers/edit_profile_controller.dart';
import '../../model/supplier_profile_model.dart';

/// Supplier Edit profile: the contact person, business address and
/// preferred language (`PATCH /supplier/profile`); the rest of the business
/// details are shown read-only.
class SupplierEditProfileController extends EditProfileController {
  /// The saved profile; null until loaded.
  SupplierProfileModel? profile;

  bool _isLoading = true;
  String? _loadError;

  final TextEditingController contactPersonController = TextEditingController();
  final TextEditingController businessAddressController = TextEditingController();

  /// `en` or `bn`.
  String locale = 'en';

  SupplierEditProfileController() {
    rebuildOnChange([contactPersonController, businessAddressController]);
  }

  @override
  bool get isLoading => _isLoading;

  @override
  String? get loadError => _loadError;

  /// Loads the profile (the one already on the stream, if any) and fills
  /// the fields.
  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notify();
    try {
      _fill(cachedProfile() ?? await fetchProfile());
    } catch (e) {
      final message = e.readableApiError;
      _loadError = message.isNotEmpty ? message : 'Could not load your profile.';
    }
    _isLoading = false;
    notify();
  }

  @override
  Future<void> retry() => load();

  void _fill(SupplierProfileModel saved) {
    profile = saved;
    contactPersonController.text = saved.contactPersonName ?? '';
    businessAddressController.text = saved.businessAddress ?? '';
    locale = saved.locale;
  }

  void selectLocale(String value) {
    locale = value;
    notify();
  }

  String get _contactPerson => contactPersonController.text.trim();
  String get _businessAddress => businessAddressController.text.trim();

  @override
  bool get hasChanges {
    final saved = profile;
    if (saved == null) return false;
    return _contactPerson != (saved.contactPersonName ?? '') ||
        _businessAddress != (saved.businessAddress ?? '') ||
        locale != saved.locale;
  }

  @override
  String get displayName =>
      _contactPerson.isNotEmpty ? _contactPerson : (profile?.contactPersonName ?? profile?.businessName ?? '');

  @override
  String? get displaySubtitle => profile?.businessName ?? profile?.email;

  @override
  String? validate() {
    if (_contactPerson.isEmpty) return 'Please enter the contact person';
    if (_businessAddress.isEmpty) return 'Please enter the business address';
    return null;
  }

  @override
  Future<bool> submit() async {
    try {
      final saved = await updateProfile(
        contactPersonName: _contactPerson,
        businessAddress: _businessAddress,
        locale: locale,
      );
      _fill(saved);
      rememberName(saved.contactPersonName ?? _contactPerson);
      ToastUtil.showSuccessMessage('profile_updated_success'.tr);
      return true;
    } catch (e) {
      final message = e.readableApiError;
      ToastUtil.showErrorMessage(message.isNotEmpty ? message : 'Failed to update profile. Please try again.');
      return false;
    }
  }

  /// The profile already loaded by another screen, if any.
  @protected
  SupplierProfileModel? cachedProfile() =>
      supplierProfileRxObj.isLoaded ? supplierProfileRxObj.profileData.value : null;

  /// Keeps the name saved at sign-in in step (shown before the profile
  /// loads, e.g. on the next app start).
  @protected
  void rememberName(String name) => appData.write(KkName, name);

  /// `GET /supplier/profile` through the Rx.
  @protected
  Future<SupplierProfileModel> fetchProfile() => supplierProfileRxObj.fetchProfile();

  /// `PATCH /supplier/profile` through the Rx.
  @protected
  Future<SupplierProfileModel> updateProfile({
    required String contactPersonName,
    required String businessAddress,
    required String locale,
  }) => supplierProfileRxObj.updateProfile(
    contactPersonName: contactPersonName,
    businessAddress: businessAddress,
    locale: locale,
  );

  @override
  void dispose() {
    contactPersonController.dispose();
    businessAddressController.dispose();
    super.dispose();
  }
}
