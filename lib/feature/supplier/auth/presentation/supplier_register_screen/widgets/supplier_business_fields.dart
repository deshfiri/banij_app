import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/supplier_register_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_validators.dart';

/// Step 1 fields: business name, contact person and business address.
class SupplierBusinessFields extends StatelessWidget {
  final SupplierRegisterProvider provider;

  const SupplierBusinessFields({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomFieldLabel(label: 'business_name'.tr, isRequired: true),
        CustomFormField(
          controller: provider.businessNameController,
          hintText: 'enter_business_name'.tr,
          validator: (val) => AuthValidators.required(val, 'err_enter_business_name'),
        ),
        UIHelper.verticalSpace(16.h),
        CustomFieldLabel(label: 'contact_person'.tr, isRequired: true),
        CustomFormField(
          controller: provider.contactPersonController,
          hintText: 'enter_contact_person'.tr,
          validator: (val) => AuthValidators.required(val, 'err_enter_contact_person'),
        ),
        UIHelper.verticalSpace(16.h),
        CustomFieldLabel(label: 'business_address'.tr, isRequired: true),
        CustomFormField(
          controller: provider.businessAddressController,
          maxline: 4,
          hintText: 'enter_business_address'.tr,
          validator: (val) => AuthValidators.required(val, 'err_enter_business_address'),
        ),
      ],
    );
  }
}
