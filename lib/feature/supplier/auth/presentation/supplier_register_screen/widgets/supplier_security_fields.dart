import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_password_field.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/supplier_register_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_validators.dart';

/// Step 3 fields: password and its confirmation.
class SupplierSecurityFields extends StatelessWidget {
  final SupplierRegisterProvider provider;

  const SupplierSecurityFields({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomFieldLabel(label: 'password'.tr, isRequired: true),
        CustomPasswordField(
          controller: provider.passwordController,
          hintText: 'create_password'.tr,
          isObscure: provider.obscurePassword,
          onToggleObscure: provider.toggleObscurePassword,
          validator: AuthValidators.strongPassword,
        ),
        UIHelper.verticalSpace(16.h),
        CustomFieldLabel(label: 'confirm_password'.tr, isRequired: true),
        CustomPasswordField(
          controller: provider.confirmPasswordController,
          hintText: 'confirm_password'.tr,
          isObscure: provider.obscureConfirmPassword,
          onToggleObscure: provider.toggleObscureConfirmPassword,
          validator: (val) => AuthValidators.confirmPassword(val, provider.passwordController.text),
        ),
      ],
    );
  }
}
