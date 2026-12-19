import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/form/form_field_note.dart';
import '../../../../../../common_widget/form/form_read_only_field.dart';
import '../../../../../../common_widget/form/form_section_card.dart';
import '../../../../../../common_widget/form/form_text_input.dart';
import '../../../../../../common_widget/form/labeled_form_field.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/partner_edit_profile_controller.dart';
import '../profile/profile_format.dart';

/// Partner Edit profile fields: name and email, then the mobile number
/// (read-only; it can't be changed here).
class PartnerProfileForm extends StatelessWidget {
  final PartnerEditProfileController controller;

  const PartnerProfileForm({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(
      children: [
        FormSectionCard(
          title: 'prof_personal_info'.tr,
          subtitle: 'How you appear across Banij.',
          icon: Icons.person_outline_rounded,
          children: [
            LabeledFormField(
              label: 'Full name *',
              field: FormTextInput(
                controller: c.nameController,
                hint: 'e.g. Mohammad Rahim',
                icon: Icons.person_outline_rounded,
              ),
            ),
            LabeledFormField(
              label: 'Email address *',
              isLast: !c.emailChanged,
              field: FormTextInput(
                controller: c.emailController,
                hint: 'name@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
              ),
            ),
            if (c.emailChanged)
              const FormFieldNote(
                text: 'You will need to verify the new email address after saving.',
                icon: Icons.mark_email_unread_outlined,
                highlighted: true,
              ),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        FormSectionCard(
          title: 'Contact',
          subtitle: 'The mobile number on your account.',
          icon: Icons.phone_iphone_rounded,
          children: [
            LabeledFormField(
              label: 'mobile_number'.tr,
              field: FormReadOnlyField(
                icon: Icons.phone_iphone_rounded,
                value: c.mobile,
                badge: profileVerifiedBadge(c.mobileVerified, hasValue: c.mobile?.isNotEmpty == true),
              ),
            ),
            const FormFieldNote(text: 'Your mobile number can\'t be changed here.'),
          ],
        ),
      ],
    );
  }
}
