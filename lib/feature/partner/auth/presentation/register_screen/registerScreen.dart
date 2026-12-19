// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../helpers/all_routes.dart';
import '../../../../../helpers/navigation_service.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../../providers/sign_up_provider.dart';
import '../../../../shared/auth/presentation/widgets/auth_bottom_navigation_bar.dart';
import '../../../../shared/auth/presentation/widgets/auth_components.dart';
import '../../../../shared/auth/presentation/widgets/auth_scaffold.dart';
import 'widgets/register_agreements_section.dart';
import 'widgets/register_details_section.dart';
import 'widgets/register_optional_section.dart';
import 'widgets/register_security_section.dart';

/// Partner sign-up in the dashboard pattern: the standard header, then
/// dashboard section cards (details, security, optional extras, terms) and
/// the back / create-account bar. State lives in [SignUpProvider].
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final SignUpProvider _formProvider;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Looked up once here: providers cannot be read from a disposed context.
    _formProvider = context.read<SignUpProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _formProvider.resetSignUpForm());
  }

  @override
  void dispose() {
    // Reset after this frame: notifying listeners while the tree is being
    // torn down would throw.
    final provider = _formProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) => provider.resetSignUpForm());
    super.dispose();
  }

  Future<void> _createAccount(SignUpProvider provider) async {
    final success = await provider.handleCreateAccount(context, _formKey);
    if (success && context.mounted) {
      final isActivated = provider.lastRegisterResponse?.user?.businessAccount?.isActivated ?? true;
      if (isActivated) {
        NavigationService.navigateToReplacementUntil(Routes.dashboardScreen);
      } else {
        NavigationService.navigateToReplacementUntil(Routes.kycVerificationScreen);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SignUpProvider>();

    return AuthScaffold(
      title: 'create_account'.tr,
      subtitle: 'enter_details_account'.tr,
      onBack: () => Navigator.pop(context),
      bottomNavigationBar: AuthBottomNavigationBar(
        continueLabel: 'create_account'.tr,
        isLoading: provider.isLoading,
        onBack: () => Navigator.pop(context),
        onContinue: () => _createAccount(provider),
      ),
      body: AuthScrollBody(
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RegisterDetailsSection(provider: provider),
                UIHelper.verticalSpace(14.h),
                RegisterSecuritySection(provider: provider),
                UIHelper.verticalSpace(14.h),
                RegisterOptionalSection(provider: provider),
                UIHelper.verticalSpace(14.h),
                RegisterAgreementsSection(provider: provider),
              ],
            ),
          ),
          UIHelper.verticalSpace(20.h),
          AuthLinkPrompt(
            prompt: 'Already have an account?'.tr,
            actionLabel: 'sign_in'.tr,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
