import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_password_field.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/sign_up_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_section_card.dart';
import '../../../../../shared/auth/presentation/widgets/auth_validators.dart';

/// Sign-up "Account security" card: password and its confirmation.
class RegisterSecuritySection extends StatelessWidget {
  final SignUpProvider provider;

  const RegisterSecuritySection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return AuthSectionCard(
      icon: Icons.lock_outline_rounded,
      title: 'account_security'.tr,
      subtitle: 'register_security_subtitle'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomFieldLabel(label: 'password'.tr),
          CustomPasswordField(
            controller: provider.passwordController,
            hintText: 'password'.tr,
            isObscure: provider.obscurePassword,
            onToggleObscure: provider.toggleObscurePassword,
            validator: AuthValidators.strongPassword,
          ),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'confirm_password'.tr),
          CustomPasswordField(
            controller: provider.confirmPasswordController,
            hintText: 'confirm_password'.tr,
            isObscure: provider.obscureConfirmPassword,
            onToggleObscure: provider.toggleObscureConfirmPassword,
            validator: (value) => AuthValidators.confirmPassword(value, provider.passwordController.text),
          ),
        ],
      ),
    );
  }
}
