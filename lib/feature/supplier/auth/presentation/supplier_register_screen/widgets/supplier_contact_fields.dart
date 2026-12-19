import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/supplier_register_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_validators.dart';

/// Step 2 fields: email, phone, and the optional trade licence and TIN.
class SupplierContactFields extends StatelessWidget {
  final SupplierRegisterProvider provider;

  const SupplierContactFields({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomFieldLabel(label: 'email_address'.tr, isRequired: true),
        CustomFormField(
          controller: provider.emailController,
          inputType: TextInputType.emailAddress,
          hintText: 'email@example.com',
          validator: AuthValidators.email,
        ),
        UIHelper.verticalSpace(16.h),
        CustomFieldLabel(label: 'phone_number'.tr, isRequired: true),
        CustomFormField(
          controller: provider.phoneController,
          inputType: TextInputType.phone,
          hintText: '+8801XXXXXXXXX',
          validator: (val) => AuthValidators.required(val, 'err_enter_phone'),
        ),
        UIHelper.verticalSpace(16.h),
        CustomFieldLabel(label: 'trade_licence_optional'.tr, isRequired: false),
        CustomFormField(controller: provider.tradeLicenceController, hintText: 'Trade licence number'.tr),
        UIHelper.verticalSpace(16.h),
        CustomFieldLabel(label: 'tin_optional'.tr, isRequired: false),
        CustomFormField(controller: provider.tinController, hintText: 'Tax identification number'.tr),
      ],
    );
  }
}
