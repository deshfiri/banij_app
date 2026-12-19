import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/sign_up_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_section_card.dart';
import '../../../../../shared/auth/presentation/widgets/auth_validators.dart';

/// Sign-up "Your details" card: name, email and mobile (with the
/// verification-code hint).
class RegisterDetailsSection extends StatelessWidget {
  final SignUpProvider provider;

  const RegisterDetailsSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);

    return AuthSectionCard(
      icon: Icons.person_outline_rounded,
      title: 'register_details_title'.tr,
      subtitle: 'register_details_subtitle'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomFieldLabel(label: 'name'.tr),
          CustomFormField(
            controller: provider.nameController,
            hintText: 'full_name'.tr,
            validator: (value) => AuthValidators.required(value, 'err_enter_name'),
          ),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'email_address'.tr),
          CustomFormField(
            controller: provider.emailController,
            inputType: TextInputType.emailAddress,
            hintText: 'email@example.com',
            validator: AuthValidators.email,
          ),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'mobile_number'.tr),
          CustomFormField(
            controller: provider.phoneController,
            inputType: TextInputType.phone,
            hintText: '+8801XXXXXXXXX',
            validator: (value) => AuthValidators.required(value, 'err_enter_phone'),
          ),
          UIHelper.verticalSpace(6.h),
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 13.sp, color: muted),
              UIHelper.horizontalSpace(4.w),
              Expanded(
                child: Text(
                  'verification_code_sent_hint'.tr,
                  style: TextStyle(fontSize: 11.5.sp, color: muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
