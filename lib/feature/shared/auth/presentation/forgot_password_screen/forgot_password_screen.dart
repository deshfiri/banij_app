import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../helpers/ui_helpers.dart';
import '../../../../../providers/forgot_password_provider.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_section_card.dart';
import 'widgets/forgot_password_form.dart';

/// Request a password reset link, in the dashboard pattern: the standard
/// header, the email form in a dashboard card and a link back to sign in.
/// State lives in [ForgotPasswordProvider].
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final ForgotPasswordProvider _formProvider;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Looked up once here: providers cannot be read from a disposed context.
    _formProvider = context.read<ForgotPasswordProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _formProvider.resetForm());
  }

  @override
  void dispose() {
    // Reset after this frame: notifying listeners while the tree is being
    // torn down would throw.
    final provider = _formProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) => provider.resetForm());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ForgotPasswordProvider>();

    return AuthScaffold(
      title: 'forgot_password_title'.tr,
      subtitle: 'forgot_password_subtitle'.tr,
      onBack: () => Navigator.pop(context),
      body: AuthScrollBody(
        children: [
          AuthSectionCard(child: ForgotPasswordForm(provider: provider, formKey: _formKey)),
          UIHelper.verticalSpace(14.h),
          AuthTextLink(
            label: 'back_to_sign_in'.tr,
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
