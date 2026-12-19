import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_dropdown_field.dart';
import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/sign_up_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_section_card.dart';

/// Sign-up "More about you" card, all optional: date of birth (date
/// picker), gender, country, nationality and partner code.
class RegisterOptionalSection extends StatelessWidget {
  final SignUpProvider provider;

  const RegisterOptionalSection({super.key, required this.provider});

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        final scheme = isDark
            ? ColorScheme.dark(
                primary: primaryOrange,
                onPrimary: Colors.white,
                surface: AppColorsTheme.cardBg(context),
                onSurface: darkTextMain,
              )
            : const ColorScheme.light(
                primary: primaryOrange,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: textMain,
              );
        return Theme(data: Theme.of(context).copyWith(colorScheme: scheme), child: child!);
      },
    );
    if (picked != null) {
      provider.setDateOfBirth(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthSectionCard(
      icon: Icons.badge_outlined,
      title: 'register_more_title'.tr,
      subtitle: 'optional_later'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomFieldLabel(label: 'date_of_birth'.tr),
          CustomFormField(
            controller: provider.dobController,
            isRead: true,
            hintText: 'mm/dd/yyyy',
            onTap: () => _selectDateOfBirth(context),
            suffixIcon: IconButton(
              icon: Icon(Icons.calendar_today_outlined, color: primaryOrange, size: 18.sp),
              onPressed: () => _selectDateOfBirth(context),
            ),
          ),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'gender'.tr),
          CustomDropdownField<String>(
            value: provider.selectedGender,
            items: provider.genderOptions,
            itemLabelBuilder: (gender) => gender,
            onChanged: provider.setSelectedGender,
          ),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'country'.tr),
          CustomDropdownField<String>(
            value: provider.selectedCountry,
            items: provider.countryOptions,
            itemLabelBuilder: (country) => country,
            onChanged: provider.setSelectedCountry,
          ),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'nationality'.tr),
          CustomFormField(controller: provider.nationalityController, hintText: 'Bangladeshi'),
          UIHelper.verticalSpace(16.h),
          CustomFieldLabel(label: 'partner_code'.tr),
          CustomFormField(controller: provider.partnerCodeController, hintText: 'optional_later'.tr),
        ],
      ),
    );
  }
}
