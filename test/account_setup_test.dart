import 'package:bbnij/feature/business/model/kyc_model.dart';
import 'package:bbnij/feature/dashboard/model/onboarding_model.dart';
import 'package:bbnij/feature/dashboard/presentation/widgets/approval_status_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

OnboardingDataModel _onboarding(Map<String, dynamic> data) => OnboardingResponseModel.fromJson({'data': data}).data!;

Map<String, dynamic> _step(String key, String state) => {'key': key, 'label': key, 'state': state};

void main() {
  group('GET /onboarding → Account setup step', () {
    test('only is_complete unlocks (activated), also sent as a string', () {
      expect(_onboarding({'is_complete': true, 'current_step': 'approval'}).isApproved, isTrue);
      expect(_onboarding({'is_complete': 'true'}).isApproved, isTrue);
      expect(_onboarding({'is_complete': '1'}).isApproved, isTrue);
      expect(
        _onboarding({
          'is_complete': false,
          'status': {'value': 'approved', 'label': 'Approved', 'tone': 'success'},
        }).isApproved,
        isFalse,
      );
      expect(_onboarding({'is_complete': '0'}).isApproved, isFalse);
    });

    test('the server action picks the step', () {
      expect(
        _onboarding({
          'action': {'label': 'Upload KYC', 'screen': 'kyc'},
        }).setupStep,
        AccountSetupStep.kyc,
      );
      expect(
        _onboarding({
          'action': {'label': 'Choose a package', 'screen': 'packages'},
        }).setupStep,
        AccountSetupStep.package,
      );
      expect(
        _onboarding({
          'action': {'label': 'Pay', 'screen': 'checkout'},
        }).setupStep,
        AccountSetupStep.package,
      );
      expect(
        _onboarding({
          'action': {'label': 'Verify', 'screen': 'email_verification'},
        }).setupStep,
        AccountSetupStep.verify,
      );
    });

    test('KYC submitted and with the reviewer (no action) → package step', () {
      final data = _onboarding({
        'current_step': 'kyc',
        'action': null,
        'steps': [
          _step('register', 'done'),
          _step('kyc', 'current'),
          _step('package', 'upcoming'),
          _step('approval', 'upcoming'),
        ],
      });
      expect(data.setupStep, AccountSetupStep.package);
    });

    test('KYC with the reviewer and the package paid → waiting for approval', () {
      final data = _onboarding({
        'current_step': 'kyc',
        'action': null,
        'steps': [
          _step('kyc', 'current'),
          _step('package', 'done'),
          _step('payment', 'done'),
          _step('approval', 'upcoming'),
        ],
      });
      expect(data.setupStep, AccountSetupStep.approval);
    });

    test('waiting at approval → approval step (dashboard still locked)', () {
      final data = _onboarding({'is_complete': false, 'current_step': 'approval', 'action': null});
      expect(data.setupStep, AccountSetupStep.approval);
      expect(data.isApproved, isFalse);
    });

    test('nothing to go on → KYC, never approval', () {
      final data = _onboarding({});
      expect(data.setupStep, AccountSetupStep.kyc);
      expect(data.isApproved, isFalse);
    });

    test('no current_step: the first step not done', () {
      final data = _onboarding({
        'steps': [_step('kyc', 'done'), _step('packages', 'current'), _step('approval', 'upcoming')],
        'action': {'label': 'Choose', 'screen': null},
      });
      expect(data.setupStep, AccountSetupStep.package);
    });

    group('mobile verification is optional', () {
      final mobileAction = {'label': 'Verify your mobile number', 'screen': 'mobile_verification'};
      List<Map<String, dynamic>> funnel({
        String email = 'upcoming',
        String kyc = 'upcoming',
        String pkg = 'upcoming',
      }) => [
        _step('register', 'done'),
        _step('mobile_verification', 'current'),
        _step('email_verification', email),
        _step('kyc', kyc),
        _step('package', pkg),
        _step('approval', 'upcoming'),
      ];

      test('never the verify step: on to KYC', () {
        final data = _onboarding({'current_step': 'mobile_verification', 'action': mobileAction, 'steps': funnel()});
        expect(data.waitsOnSkippedStep(), isTrue);
        expect(data.resolveStep(emailVerified: true), AccountSetupStep.kyc);
      });

      test('KYC already handed in → package, never KYC again', () {
        final data = _onboarding({'current_step': 'mobile_verification', 'action': mobileAction, 'steps': funnel()});
        expect(data.resolveStep(emailVerified: true, kycHandedIn: true), AccountSetupStep.package);
      });

      test('a required email step still shows until the email is verified', () {
        final data = _onboarding({'current_step': 'mobile_verification', 'action': mobileAction, 'steps': funnel()});
        expect(data.resolveStep(emailVerified: false), AccountSetupStep.verify);
        expect(data.resolveStep(emailVerified: true), AccountSetupStep.kyc);
      });

      test('everything else done → waiting for approval', () {
        final data = _onboarding({
          'current_step': 'mobile_verification',
          'action': mobileAction,
          'steps': funnel(email: 'done', kyc: 'done', pkg: 'done'),
        });
        expect(data.resolveStep(), AccountSetupStep.approval);
      });

      test('no steps sent: KYC, or package once KYC is handed in', () {
        final data = _onboarding({'action': mobileAction});
        expect(data.resolveStep(), AccountSetupStep.kyc);
        expect(data.resolveStep(kycHandedIn: true), AccountSetupStep.package);
      });

      test('waiting on the mobile step (no action) is skipped too', () {
        final data = _onboarding({
          'current_step': 'mobile_verification',
          'action': null,
          'steps': funnel(email: 'done'),
        });
        expect(data.waitsOnSkippedStep(), isTrue);
        expect(data.resolveStep(emailVerified: true), AccountSetupStep.kyc);
      });

      test('an email action is still a step; "identity" is KYC', () {
        expect(
          _onboarding({
            'action': {'label': 'Verify email', 'screen': 'email_verification'},
          }).setupStep,
          AccountSetupStep.verify,
        );
        expect(AccountSetupStep.forKey('identity_verification'), AccountSetupStep.kyc);
        expect(AccountSetupStep.isOptional('mobile_verification'), isTrue);
        expect(AccountSetupStep.isOptional('email_verification'), isFalse);
      });
    });

    group('email verification: Skip for now', () {
      final emailAction = {'label': 'Verify your email address', 'screen': 'email_verification'};
      List<Map<String, dynamic>> funnel({String kyc = 'upcoming', String pkg = 'upcoming'}) => [
        _step('register', 'done'),
        _step('mobile_verification', 'done'),
        _step('email_verification', 'current'),
        _step('kyc', kyc),
        _step('package', pkg),
        _step('approval', 'upcoming'),
      ];

      test('not skipped: the email step', () {
        final data = _onboarding({'current_step': 'email_verification', 'action': emailAction, 'steps': funnel()});
        expect(data.waitsOnSkippedStep(), isFalse);
        expect(data.resolveStep(kycHandedIn: true), AccountSetupStep.verify);
      });

      test('skipped after KYC was handed in → package selection', () {
        final data = _onboarding({'current_step': 'email_verification', 'action': emailAction, 'steps': funnel()});
        expect(data.waitsOnSkippedStep(emailSkipped: true), isTrue);
        expect(data.resolveStep(kycHandedIn: true, emailSkipped: true), AccountSetupStep.package);
      });

      test('skipped before KYC → KYC first, never past it', () {
        final data = _onboarding({'current_step': 'email_verification', 'action': emailAction, 'steps': funnel()});
        expect(data.resolveStep(emailSkipped: true), AccountSetupStep.kyc);
      });

      test('skipped, KYC and package done → waiting for approval', () {
        final data = _onboarding({
          'current_step': 'email_verification',
          'action': emailAction,
          'steps': funnel(kyc: 'done', pkg: 'done'),
        });
        expect(data.resolveStep(emailSkipped: true), AccountSetupStep.approval);
      });

      test('a skip never hides what the server asks for next (packages)', () {
        final data = _onboarding({
          'action': {'label': 'Choose a package', 'screen': 'packages'},
        });
        expect(data.resolveStep(emailSkipped: true), AccountSetupStep.package);
      });
    });

    group('after the package is paid: wait for approval, never the package again', () {
      test('server still sits on a skipped email step → approval', () {
        final data = _onboarding({
          'current_step': 'email_verification',
          'action': {'label': 'Verify your email address', 'screen': 'email_verification'},
          'steps': [
            _step('email_verification', 'current'),
            _step('kyc', 'upcoming'),
            _step('package', 'upcoming'),
            _step('payment', 'upcoming'),
            _step('approval', 'upcoming'),
          ],
        });
        expect(data.resolveStep(emailSkipped: true, kycHandedIn: true), AccountSetupStep.package);
        expect(
          data.resolveStep(emailSkipped: true, kycHandedIn: true, activationPaid: true),
          AccountSetupStep.approval,
        );
      });

      test('server not caught up with the payment (still "checkout") → approval', () {
        final data = _onboarding({
          'action': {'label': 'Pay', 'screen': 'checkout'},
        });
        expect(data.asksToChoosePackage, isFalse);
        expect(data.resolveStep(), AccountSetupStep.package);
        expect(data.resolveStep(activationPaid: true), AccountSetupStep.approval);
      });

      test('server asks to choose a package again → package', () {
        final data = _onboarding({
          'action': {'label': 'Choose a package', 'screen': 'packages'},
        });
        expect(data.asksToChoosePackage, isTrue);
        expect(data.resolveStep(activationPaid: true), AccountSetupStep.package);
      });

      test('KYC with the reviewer and the package paid → approval', () {
        final data = _onboarding({
          'current_step': 'kyc',
          'action': null,
          'steps': [_step('kyc', 'current')],
        });
        expect(data.resolveStep(), AccountSetupStep.package);
        expect(data.resolveStep(activationPaid: true), AccountSetupStep.approval);
      });

      test('no steps sent, KYC handed in and paid → approval', () {
        final data = _onboarding({
          'action': {'label': 'Verify', 'screen': 'mobile_verification'},
        });
        expect(data.resolveStep(kycHandedIn: true, activationPaid: true), AccountSetupStep.approval);
      });

      test('approved: unlocked whatever else is known', () {
        final data = _onboarding({'is_complete': true, 'action': null});
        expect(data.isApproved, isTrue);
        expect(data.resolveStep(), AccountSetupStep.approval);
      });
    });

    test('feedback and blocked reason are read, blanks ignored', () {
      final data = _onboarding({'feedback': 'Trade licence is blurry', 'blocked_reason': ''});
      expect(data.feedback, 'Trade licence is blurry');
      expect(data.blockedReason, isNull);
    });
  });

  group('KYC round handed in (GET /kyc submission)', () {
    KycSubmissionModel round(Map<String, dynamic> json) => KycSubmissionModel.fromJson(json);

    test('with a reviewer or approved: handed in', () {
      expect(round({'status': 'submitted', 'is_editable': false}).isHandedIn, isTrue);
      expect(round({'status': 'under_review', 'is_editable': 'false'}).isHandedIn, isTrue);
      expect(round({'status': 'approved'}).isHandedIn, isTrue);
      expect(round({'status': 'something_new', 'is_editable': 0}).isHandedIn, isTrue);
    });

    test('draft or sent back: not handed in', () {
      expect(round({'status': 'draft', 'is_editable': true}).isHandedIn, isFalse);
      expect(round({'status': 'correction_required', 'is_editable': true}).isHandedIn, isFalse);
      expect(round({'status': 'returned', 'is_editable': false}).isHandedIn, isFalse);
      expect(round({}).isHandedIn, isFalse);
    });
  });

  group('ApprovalStatusCardWidget', () {
    Future<void> pump(WidgetTester tester, String? tone) => tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: ApprovalStatusCardWidget(badgeLabel: 'Under review', message: 'With our team', tone: tone),
          ),
        ),
      ),
    );

    testWidgets('waiting: hourglass, not the approved check', (tester) async {
      await pump(tester, 'warning');
      expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsNothing);
      expect(find.text('UNDER REVIEW'), findsOneWidget);
    });

    testWidgets('approved: green check', (tester) async {
      await pump(tester, 'success');
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
    });
  });
}
