import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_checkbox_tile.dart';
import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../common_widget/custom_password_field.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/auth_provider.dart';
import '../../widgets/auth_components.dart';
import '../../widgets/auth_validators.dart';
import 'login_account_type_switch.dart';

/// The sign-in form: account type (Partner | Supplier), email and password
/// with leading icons, remember me beside "Forgot password?", and the Sign
/// in button. State lives in [AuthProvider].
class LoginForm extends StatelessWidget {
  final AuthProvider provider;
  final GlobalKey<FormState> formKey;
  final VoidCallback onForgotPassword;

  const LoginForm({super.key, required this.provider, required this.formKey, required this.onForgotPassword});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final labelSize = 13.5.sp;

    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomFieldLabel(label: 'login_account_type'.tr, fontSize: labelSize),
            LoginAccountTypeSwitch(
              isSupplier: provider.isSupplierRegister,
              onChanged: provider.toggleSupplierRegister,
            ),
            UIHelper.verticalSpace(20.h),

            CustomFieldLabel(label: 'email_address'.tr, fontSize: labelSize),
            CustomFormField(
              controller: provider.emailController,
              inputType: TextInputType.emailAddress,
              hintText: 'enter_email'.tr,
              autofillHints: const [AutofillHints.email],
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 18.sp, color: muted),
              validator: AuthValidators.email,
            ),
            UIHelper.verticalSpace(16.h),

            CustomFieldLabel(label: 'password'.tr, fontSize: labelSize),
            CustomPasswordField(
              controller: provider.passwordController,
              hintText: 'enter_password'.tr,
              isObscure: provider.obscurePassword,
              onToggleObscure: provider.toggleObscurePassword,
              autofillHints: const [AutofillHints.password],
              prefixIcon: Icon(Icons.lock_outline_rounded, size: 18.sp, color: muted),
              validator: AuthValidators.loginPassword,
              // The keyboard's Done key signs in.
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => provider.handleSignIn(context, formKey),
            ),
            UIHelper.verticalSpace(14.h),

            Row(
              children: [
                Expanded(
                  child: CustomCheckboxTile(
                    value: provider.rememberMe,
                    onChanged: provider.toggleRememberMe,
                    label: 'remember_me'.tr,
                    labelStyle: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onForgotPassword,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: Text(
                      'forgot_password'.tr,
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: primaryOrange),
                    ),
                  ),
                ),
              ],
            ),
            UIHelper.verticalSpace(22.h),

            AuthPrimaryButton(
              label: 'sign_in'.tr,
              trailingIcon: Icons.arrow_forward_rounded,
              isLoading: provider.isLoading,
              onPressed: () => provider.handleSignIn(context, formKey),
            ),
          ],
        ),
      ),
    );
  }
}
