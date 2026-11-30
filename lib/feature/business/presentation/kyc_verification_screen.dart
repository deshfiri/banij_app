import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../providers/dashboard_provider.dart';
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
      ..fetchOnboardingStatus()
      ..fetchDashboard();
    navigator.pushNamedAndRemoveUntil(Routes.dashboardScreen, (route) => false);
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

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsTheme.background(context),
      bottomNavigationBar: AuthBottomNavigationBar(
        continueLabel: 'submit_kyc'.tr,
        onBack: () => goBack(context),
        onContinue: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('kyc_submitted_success'.tr),
              backgroundColor: primaryOrange,
              duration: const Duration(seconds: 2),
            ),
          );
        },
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
                            const KycSubmitCard(),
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
