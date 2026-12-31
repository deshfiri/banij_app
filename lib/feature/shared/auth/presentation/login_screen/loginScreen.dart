// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../helpers/all_routes.dart';
import '../../../../../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_section_card.dart';
import 'widgets/login_form.dart';
import 'widgets/login_sign_up_footer.dart';

/// Sign-in screen in the partner dashboard pattern: the standard header
/// (logo, theme/language switches, welcome title), the form (account type,
/// email, password, remember me, Sign in) in a dashboard card, and the
/// sign-up footer for the chosen account type at the bottom of the screen.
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
        footer: LoginSignUpFooter(
          isSupplier: authProvider.isSupplierRegister,
          onSignUp: () => _openSignUp(authProvider),
        ),
        children: [

          AuthSectionCard(
            child: LoginForm(
              provider: authProvider,
              formKey: _formKey,
              onForgotPassword: () => _openForgotPassword(authProvider),
            ),
          ),
        ],
      ),
    );
  }
}
