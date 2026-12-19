import 'package:flutter/widgets.dart';

import '../../../../../providers/account_provider.dart';
import '../../../dashboard/model/current_user_model.dart';
import 'edit_profile_controller.dart';

/// Partner Edit profile: name and email (`PATCH /profile`, through
/// [AccountProvider] so the profile shows the saved values), with the
/// mobile number and verification state shown read-only from [user].
class PartnerEditProfileController extends EditProfileController {
  final AccountProvider account;

  /// The signed-in person (`/auth/me`) for the read-only details; null
  /// until it has loaded.
  final CurrentUserData? user;

  final String _savedName;
  final String _savedEmail;

  late final TextEditingController nameController = TextEditingController(text: _savedName);
  late final TextEditingController emailController = TextEditingController(text: _savedEmail);

  PartnerEditProfileController({required this.account, this.user})
    : _savedName = _firstNonEmpty([account.nameController.text, user?.name]),
      _savedEmail = _firstNonEmpty([account.emailController.text, user?.email]) {
    rebuildOnChange([nameController, emailController]);
  }

  String get _name => nameController.text.trim();
  String get _email => emailController.text.trim();

  @override
  bool get hasChanges => _name != _savedName || _email != _savedEmail;

  /// The email differs from the saved one: it will need verifying again.
  bool get emailChanged => _email.toLowerCase() != _savedEmail.toLowerCase();

  @override
  String get displayName => _name.isNotEmpty ? _name : _savedName;

  @override
  String? get displaySubtitle => _email.isNotEmpty ? _email : null;

  String? get mobile => user?.mobile;
  bool? get mobileVerified => user?.mobileVerified;

  /// Verification of the saved email; null once it is being changed.
  bool? get emailVerified => emailChanged ? null : user?.emailVerified;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  String? validate() {
    if (_name.isEmpty) return 'Please enter your full name';
    if (!_emailPattern.hasMatch(_email)) return 'Please enter a valid email address';
    return null;
  }

  @override
  Future<bool> submit() => account.updateProfile(name: _name, email: _email);

  static String _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return '';
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
