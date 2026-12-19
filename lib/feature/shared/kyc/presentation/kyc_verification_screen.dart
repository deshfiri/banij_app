import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../providers/dashboard_provider.dart';
import '../../../../providers/kyc_verification_provider.dart';
import '../../auth/presentation/widgets/auth_bottom_navigation_bar.dart';
import 'widgets/kyc_verification/kyc_sections.dart';

/// Application & KYC: identity intro, document uploads and submit-for-review.
class KycVerificationScreen extends StatelessWidget {
  const KycVerificationScreen({super.key});

  /// Back (header, bottom bar and the phone's back): to the screen that
  /// opened this one; when this is the first screen (right after sign-up,
  /// or signing in before activation) there is none, so to Account setup
  /// on the dashboard.
  static void goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    // The provider may predate sign-in: reload the setup steps for this
    // account and open the dashboard on its home (Account setup) tab.
    DashboardProvider? dashboard;
    try {
      dashboard = context.read<DashboardProvider>();
    } on ProviderNotFoundException {
      dashboard = null; // Not registered (tests): just navigate.
    }
    dashboard
      ?..setBottomNavIndex(0)
      ..refreshAccountSetup();
    navigator.pushNamedAndRemoveUntil(Routes.dashboardScreen, (route) => false);
  }

  /// After the documents are submitted for review: on to package selection
  /// (Account setup step 4). Back to the screen that opened KYC when there
  /// is one (the dashboard then shows the package step; Verification history
  /// stays as it was); when KYC is the only screen — right after sign-up —
  /// the dashboard opens on it instead of leaving a blank screen. The
  /// dashboard stays locked until the account is approved.
  static void goToPackageSelection(BuildContext context) {
    try {
      // Package step now, then the server's view of the account (and the
      // packages for this account — the list may predate sign-in).
      context.read<DashboardProvider>().onKycSubmitted();
    } on ProviderNotFoundException {
      // Not registered (tests): just navigate.
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushNamedAndRemoveUntil(Routes.dashboardScreen, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goBack(context);
      },
      child: _buildScaffold(context),
    );
  }

  /// Submits the documents (bottom bar and card button alike), then on to
  /// package selection.
  static Future<void> _submit(BuildContext context) async {
    final submitted = await context.read<KycVerificationProvider>().submitVerification();
    if (submitted && context.mounted) goToPackageSelection(context);
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      bottomNavigationBar: AuthBottomNavigationBar(
        continueLabel: 'submit_kyc'.tr,
        isLoading: context.select<KycVerificationProvider, bool>((p) => p.isSubmitting),
        onBack: () => goBack(context),
        onContinue: () => _submit(context),
      ),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'application_and_kyc_title'.tr,
            subtitle: 'kyc_header_desc'.tr,
            onBack: () => goBack(context),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final horizontalPadding = constraints.maxWidth > 792
                      ? (constraints.maxWidth - 760) / 2
                      : 16.w;
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      20.h,
                      horizontalPadding,
                      28.h,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const KycIntroSection(),
                            SizedBox(height: 18.h),
                            const KycDocumentsCard(),
                            SizedBox(height: 20.h),
                            KycSubmitCard(onSubmitted: () => goToPackageSelection(context)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
