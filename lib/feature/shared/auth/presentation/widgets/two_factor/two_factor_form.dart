import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/two_factor_challenge_controller.dart';
import '../auth_components.dart';
import 'two_factor_text_field.dart';

/// The 2FA form: the authenticator code (or a recovery code), the device
/// name, the switch between the two code kinds and the verify button.
class TwoFactorForm extends StatelessWidget {
  final TwoFactorChallengeController controller;
  final VoidCallback onVerify;

  const TwoFactorForm({super.key, required this.controller, required this.onVerify});

  @override
  Widget build(BuildContext context) {
    final usingRecovery = controller.isUsingRecoveryCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!usingRecovery) ...[
          TwoFactorFieldLabel('Authenticator Code'.tr),
          TwoFactorTextField(
            controller: controller.codeController,
            hintText: '123456',
            keyboardType: TextInputType.number,
            maxLength: 6,
            isCode: true,
          ),
        ] else ...[
          TwoFactorFieldLabel('Recovery Code'.tr),
          TwoFactorTextField(controller: controller.recoveryCodeController, hintText: 'Enter recovery code'.tr),
        ],
        UIHelper.verticalSpace(16.h),
        TwoFactorFieldLabel('Device Name'.tr),
        TwoFactorTextField(controller: controller.deviceNameController, hintText: 'Mobile Device'),
        UIHelper.verticalSpace(10.h),
        AuthTextLink(
          label: (usingRecovery ? 'Use authenticator code instead' : 'Use a recovery code instead').tr,
          icon: usingRecovery ? Icons.pin_outlined : Icons.key_rounded,
          onTap: controller.toggleRecoveryCode,
        ),
        UIHelper.verticalSpace(10.h),
        GradientButton(
          label: 'Verify & Sign In'.tr,
          trailingIcon: Icons.verified_user_rounded,
          isLoading: controller.isLoading,
          onPressed: onVerify,
        ),
      ],
    );
  }
}
