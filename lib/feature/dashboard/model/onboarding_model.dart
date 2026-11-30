import 'dart:convert';

/// `GET /onboarding` (`OnboardingProgressResource`): where the business
/// account is on its way to activation.
class OnboardingResponseModel {
  final OnboardingDataModel? data;
  final bool? success;
  final String? message;

  OnboardingResponseModel({this.data, this.success, this.message});

  factory OnboardingResponseModel.fromRawJson(String str) => OnboardingResponseModel.fromJson(json.decode(str));

  factory OnboardingResponseModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return OnboardingResponseModel(
      data: raw is Map<String, dynamic>
          ? OnboardingDataModel.fromJson(raw)
          : (json.containsKey('current_step') || json.containsKey('is_complete')
                ? OnboardingDataModel.fromJson(json)
                : null),
      success: json['success'] is bool ? json['success'] as bool : true,
      message: json['message']?.toString(),
    );
  }
}

/// The app's five Account setup steps (the stepper on the dashboard).
abstract final class AccountSetupStep {
  static const int register = 1;
  static const int verify = 2;
  static const int kyc = 3;
  static const int package = 4;
  static const int approval = 5;

  /// App step for a server step key (`current_step`, `steps[].key`) or an
  /// action screen (`kyc`, `packages`, `checkout`, `mobile_verification`,
  /// `email_verification`). Null when the key is unknown.
  static int? forKey(String? key) {
    final k = key?.trim().toLowerCase() ?? '';
    if (k.isEmpty) return null;
    if (k.contains('kyc') || k.contains('document') || k.contains('identity')) return kyc;
    if (k.contains('package') ||
        k.contains('plan') ||
        k.contains('checkout') ||
        k.contains('payment') ||
        k.contains('subscription')) {
      return package;
    }
    if (k.contains('approv') || k.contains('review') || k.contains('activat')) return approval;
    if (k.contains('verif') ||
        k.contains('mobile') ||
        k.contains('email') ||
        k.contains('phone') ||
        k.contains('otp')) {
      return verify;
    }
    if (k.contains('regist') || k.contains('account') || k.contains('sign')) return register;
    return null;
  }

  /// Steps the setup never waits on. Mobile number verification is
  /// optional: an account goes on to KYC, package and approval without it.
  /// (Whether the server itself asks for it is an admin setting —
  /// `GET /verification/mobile` answers `required`.)
  static bool isOptional(String? key) {
    final k = key?.trim().toLowerCase() ?? '';
    return k.contains('mobile') || k.contains('phone') || k.contains('sms');
  }

  /// An email verification step (`email_verification`).
  static bool isEmail(String? key) => key?.toLowerCase().contains('email') == true;

  /// Steps the app moves past: mobile verification always, and email
  /// verification once the person tapped "Skip for now" ([emailSkipped]).
  static bool isSkipped(String? key, {bool emailSkipped = false}) => isOptional(key) || (emailSkipped && isEmail(key));
}

class OnboardingDataModel {
  /// True once the account is activated (approved and paid): the only thing
  /// that unlocks the dashboard.
  final bool isComplete;

  /// Key of the step the account is on.
  final String? currentStep;

  /// Every step in order.
  final List<OnboardingStepModel> steps;

  /// The single next thing to do; null when there is only waiting (e.g. the
  /// review team is checking the account).
  final OnboardingActionModel? action;

  /// Why the account cannot proceed, in the applicant's own words.
  final String? blockedReason;

  /// The reviewer's message (e.g. why KYC was sent back).
  final String? feedback;
  final OnboardingStatusModel? status;

  OnboardingDataModel({
    this.isComplete = false,
    this.currentStep,
    this.steps = const [],
    this.action,
    this.blockedReason,
    this.feedback,
    this.status,
  });

  bool get isApproved => isComplete;

  /// The Account setup step to show (see [resolveStep]).
  int get setupStep => resolveStep();

  /// The server's next thing to do is a step the app moves past — the
  /// optional mobile verification, or a skipped email verification — so its
  /// own steps after it may still read "upcoming".
  bool waitsOnSkippedStep({bool emailSkipped = false}) {
    bool skipped(String? key) => AccountSetupStep.isSkipped(key, emailSkipped: emailSkipped);
    return skipped(action?.screen) || (action == null && skipped(currentStep));
  }

  /// The server asks to choose a package (`packages`), not to pay for one.
  bool get asksToChoosePackage {
    final screen = action?.screen?.toLowerCase() ?? '';
    return screen.contains('package') && !screen.contains('checkout') && !screen.contains('payment');
  }

  /// The Account setup step to show:
  ///
  /// 1. Activated → approval (the dashboard is unlocked anyway).
  /// 2. Only a step the app moves past is asked for (the optional mobile
  ///    verification, or email verification after "Skip for now" —
  ///    [emailSkipped]) → the next required step not done. Its steps may not
  ///    have caught up while the server sits on that step, so
  ///    [emailVerified] (profile), [kycHandedIn] (the KYC round) and
  ///    [activationPaid] (the activation payment) say what is already done.
  /// 3. The server's next action (`kyc` → KYC, `packages` / `checkout` →
  ///    package, `email_verification` → verify). A paid activation never
  ///    goes back to the package step for `checkout` — the server just
  ///    hasn't caught up with the payment yet.
  /// 4. Otherwise the account is waiting: KYC handed in and with the review
  ///    team → package (it can be chosen meanwhile), or approval once the
  ///    package is paid too; any other step as the server reports it.
  int resolveStep({
    bool emailVerified = false,
    bool kycHandedIn = false,
    bool emailSkipped = false,
    bool activationPaid = false,
  }) {
    if (isComplete) return AccountSetupStep.approval;

    if (waitsOnSkippedStep(emailSkipped: emailSkipped)) {
      for (final step in steps) {
        if (step.isDone || AccountSetupStep.isSkipped(step.key, emailSkipped: emailSkipped)) continue;
        final mapped = AccountSetupStep.forKey(step.key);
        if (mapped == null || mapped == AccountSetupStep.register) continue;
        if (mapped == AccountSetupStep.verify && (emailVerified || emailSkipped)) continue;
        if (mapped == AccountSetupStep.kyc && kycHandedIn) continue;
        if (mapped == AccountSetupStep.package && activationPaid) continue;
        return mapped;
      }
      // Every listed step is done or moved past: waiting for approval. With
      // no steps listed, what the app knows decides.
      if (steps.any((s) => AccountSetupStep.forKey(s.key) == AccountSetupStep.kyc)) return AccountSetupStep.approval;
      if (!kycHandedIn) return AccountSetupStep.kyc;
      return activationPaid ? AccountSetupStep.approval : AccountSetupStep.package;
    }

    final byAction = AccountSetupStep.forKey(action?.screen);
    if (byAction != null) {
      if (byAction == AccountSetupStep.package && activationPaid && !asksToChoosePackage) {
        return AccountSetupStep.approval;
      }
      return byAction;
    }

    final current = AccountSetupStep.isOptional(currentStep) ? null : AccountSetupStep.forKey(currentStep);
    final waitingAt = current ?? _firstOpenStep;
    if (waitingAt == null) return AccountSetupStep.kyc;
    if (waitingAt == AccountSetupStep.kyc) {
      return _isDone(AccountSetupStep.package) || activationPaid ? AccountSetupStep.approval : AccountSetupStep.package;
    }
    if (waitingAt == AccountSetupStep.package && activationPaid) return AccountSetupStep.approval;
    return waitingAt;
  }

  /// App step of the first required server step not done yet.
  int? get _firstOpenStep {
    for (final step in steps) {
      if (step.isDone || AccountSetupStep.isOptional(step.key)) continue;
      final mapped = AccountSetupStep.forKey(step.key);
      if (mapped != null) return mapped;
    }
    return null;
  }

  /// Every server step that maps to [appStep] is done (false when none does).
  bool _isDone(int appStep) {
    final matching = steps.where((s) => AccountSetupStep.forKey(s.key) == appStep).toList();
    return matching.isNotEmpty && matching.every((s) => s.isDone);
  }

  factory OnboardingDataModel.fromJson(Map<String, dynamic> json) => OnboardingDataModel(
    isComplete: _bool(json['is_complete']),
    currentStep: _text(json['current_step']),
    steps: json['steps'] is List
        ? [
            for (final s in json['steps'] as List)
              if (s is Map<String, dynamic>) OnboardingStepModel.fromJson(s),
          ]
        : const [],
    action: json['action'] is Map<String, dynamic> ? OnboardingActionModel.fromJson(json['action']) : null,
    blockedReason: _text(json['blocked_reason']),
    feedback: _text(json['feedback']),
    status: json['status'] is Map<String, dynamic>
        ? OnboardingStatusModel.fromJson(json['status'])
        : (json['status'] is String ? OnboardingStatusModel(value: json['status'], label: json['status']) : null),
  );
}

class OnboardingStepModel {
  final String? key;
  final String? label;

  /// `done`, `current`, `blocked` or `upcoming`.
  final String? state;

  OnboardingStepModel({this.key, this.label, this.state});

  bool get isDone => state?.toLowerCase() == 'done';

  factory OnboardingStepModel.fromJson(Map<String, dynamic> json) =>
      OnboardingStepModel(key: _text(json['key']), label: _text(json['label']), state: _text(json['state']));
}

/// The next thing to do: a label and the screen that does it.
class OnboardingActionModel {
  final String? label;
  final String? screen;

  OnboardingActionModel({this.label, this.screen});

  factory OnboardingActionModel.fromJson(Map<String, dynamic> json) =>
      OnboardingActionModel(label: _text(json['label']), screen: _text(json['screen']));
}

class OnboardingStatusModel {
  final String? value;
  final String? label;

  /// e.g. `success`, `warning`, `danger`, `info`.
  final String? tone;

  OnboardingStatusModel({this.value, this.label, this.tone});

  factory OnboardingStatusModel.fromJson(Map<String, dynamic> json) =>
      OnboardingStatusModel(value: _text(json['value']), label: _text(json['label']), tone: _text(json['tone']));
}

/// `true`, `1`, `"true"`, `"1"` (the API documents `is_complete` as a string).
bool _bool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value?.toString().trim().toLowerCase();
  return text == 'true' || text == '1' || text == 'yes';
}

/// Non-empty trimmed text, or null.
String? _text(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty || text == 'null' ? null : text;
}
