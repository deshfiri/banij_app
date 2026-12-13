// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/auth_provider.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_section_card.dart';
import 'widgets/login_form.dart';

/// Sign-in screen in the partner dashboard pattern: the standard header
/// (logo, theme/language switches, welcome title), the form (account type,
/// email, password, remember me, Sign in) in a dashboard card, then the
/// sign-up prompt for the chosen account type.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthProvider _formProvider;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Looked up once here: providers cannot be read from a disposed context.
    _formProvider = context.read<AuthProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _formProvider.resetLoginForm());
  }

  @override
  void dispose() {
    // Reset after this frame: notifying listeners while the tree is being
    // torn down would throw.
    final provider = _formProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) => provider.resetLoginForm());
    super.dispose();
  }

  void _openForgotPassword(AuthProvider authProvider) {
    authProvider.resetLoginForm();
    Navigator.pushNamed(context, Routes.forgotPasswordScreen);
  }

  void _openSignUp(AuthProvider provider) {
    final isSupplier = provider.isSupplierRegister;
    provider.resetLoginForm();
    Navigator.pushNamed(context, isSupplier ? Routes.supplierRegisterScreen : Routes.signupScreen);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return AuthScaffold(
      title: 'welcome_back'.tr,
      subtitle: 'sign_in_workspace'.tr,
      body: AuthScrollBody(
        children: [
          AuthSectionCard(
            child: LoginForm(
              provider: authProvider,
              formKey: _formKey,
              onForgotPassword: () => _openForgotPassword(authProvider),
            ),
          ),
          UIHelper.verticalSpace(22.h),
          AuthLinkPrompt(
            prompt: authProvider.isSupplierRegister ? 'become_supplier_prompt'.tr : 'new_platform'.tr,
            actionLabel: authProvider.isSupplierRegister ? 'become_supplier'.tr : 'create_account'.tr,
            onTap: () => _openSignUp(authProvider),
          ),
        ],
      ),
    );
  }
}
