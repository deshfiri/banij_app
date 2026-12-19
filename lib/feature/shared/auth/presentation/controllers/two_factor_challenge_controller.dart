import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../helpers/helpers_method.dart';
import '../../../../../networks/api_access.dart';
import '../../model/response_model.dart';
import '../../model/two_factor_challenge_model.dart';

/// Why the 2FA step did not sign in: the code is missing or too short, the
/// server returned no session, or the account cannot sign in. [message] is
/// the toast text.
class TwoFactorChallengeProblem implements Exception {
  final String message;

  const TwoFactorChallengeProblem(this.message);

  @override
  String toString() => message;
}

/// State of the second sign-in step: the authenticator code (or a recovery
/// code instead), the device name (prefilled with this phone's name) and
/// whether the challenge is being sent.
class TwoFactorChallengeController extends ChangeNotifier {
  static const String _defaultDeviceName = 'Mobile Device';

  final String challengeToken;
  final TextEditingController codeController = TextEditingController();
  final TextEditingController recoveryCodeController = TextEditingController();
  final TextEditingController deviceNameController = TextEditingController(text: _defaultDeviceName);

  bool _usingRecoveryCode = false;
  bool _isLoading = false;
  bool _disposed = false;

  TwoFactorChallengeController(this.challengeToken) {
    _prefillDeviceName();
  }

  bool get isUsingRecoveryCode => _usingRecoveryCode;
  bool get isLoading => _isLoading;

  /// This phone's name (shown in the signed-in devices list), unless the
  /// person has already typed one.
  Future<void> _prefillDeviceName() async {
    final label = await loadDeviceLabel();
    if (!_disposed && deviceNameController.text == _defaultDeviceName) deviceNameController.text = label;
  }

  void toggleRecoveryCode() {
    _usingRecoveryCode = !_usingRecoveryCode;
    _notify();
  }

  /// Checks the code, sends the challenge and checks the session it
  /// returns (account present and active, like the password step), then
  /// awaits [onVerified] with it. [isLoading] stays true until that
  /// finishes. Throws [TwoFactorChallengeProblem] for a missing code, no
  /// session or an account that cannot sign in; other failures (network,
  /// wrong code) are rethrown as they come.
  Future<void> verify({required Future<void> Function(String token, UserModel? user) onVerified}) async {
    final code = codeController.text.trim();
    final recoveryCode = recoveryCodeController.text.trim();
    final deviceName = deviceNameController.text.trim();

    if (_usingRecoveryCode) {
      if (recoveryCode.isEmpty) throw TwoFactorChallengeProblem('Please enter your recovery code'.tr);
    } else if (code.isEmpty || code.length < 6) {
      throw TwoFactorChallengeProblem('Please enter a valid 6-digit authenticator code'.tr);
    }

    _isLoading = true;
    _notify();
    try {
      final res = await sendChallenge({
        "challenge_token": challengeToken,
        if (!_usingRecoveryCode) "code": code,
        if (_usingRecoveryCode) "recovery_code": recoveryCode,
        "device_name": deviceName.isNotEmpty ? deviceName : _defaultDeviceName,
      });
      if (_disposed) return;
      final token = res.accessToken;
      if (token == null || token.isEmpty) {
        throw TwoFactorChallengeProblem(
          res.message ?? 'Verification did not return a session. Please sign in again.'.tr,
        );
      }
      // `user` arrives as JSON: parse it (reading fields off the raw map would crash).
      final rawUser = res.user;
      final user = rawUser is Map ? UserModel.fromJson(Map<String, dynamic>.from(rawUser)) : null;
      final problem = loginResponseProblem(LoginResponse(token: token, user: user));
      if (problem != null) throw TwoFactorChallengeProblem(problem);
      await onVerified(token, user);
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// This phone's readable name.
  @protected
  Future<String> loadDeviceLabel() => deviceLabel();

  /// The challenge through the Rx (`POST` two-factor challenge).
  @protected
  Future<TwoFactorChallengeModel> sendChallenge(Map<String, dynamic> body) =>
      twoFactorChallengeRxObj.verifyTwoFactor(body);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    codeController.dispose();
    recoveryCodeController.dispose();
    deviceNameController.dispose();
    super.dispose();
  }
}
