import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/forgot_password_provider.dart';
import '../../widgets/auth_validators.dart';

/// Email field and the "Send reset instructions" button. State lives in
/// [ForgotPasswordProvider].
class ForgotPasswordForm extends StatelessWidget {
  final ForgotPasswordProvider provider;
  final GlobalKey<FormState> formKey;

  const ForgotPasswordForm({super.key, required this.provider, required this.formKey});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomFieldLabel(label: 'email_address'.tr),
          CustomFormField(
            controller: provider.emailController,
            inputType: TextInputType.emailAddress,
            hintText: 'enter_email'.tr,
            autofillHints: const [AutofillHints.email],
            validator: (value) => AuthValidators.email(
              value,
              emptyKey: 'please_enter_email',
              invalidKey: 'valid_email_address',
            ),
          ),
          UIHelper.verticalSpace(24.h),
          GradientButton(
            label: 'send_reset_instructions'.tr,
            isLoading: provider.isLoading,
            onPressed: () async {
              await provider.sendResetLink(context, formKey);
            },
          ),
        ],
      ),
    );
  }
}
