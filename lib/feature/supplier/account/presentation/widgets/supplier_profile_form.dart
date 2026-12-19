import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common_widget/form/form_field_note.dart';
import '../../../../../common_widget/form/form_read_only_field.dart';
import '../../../../../common_widget/form/form_section_card.dart';
import '../../../../../common_widget/form/form_text_input.dart';
import '../../../../../common_widget/form/labeled_form_field.dart';
import '../../../../../common_widget/segmented_pill_tabs.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../controllers/supplier_edit_profile_controller.dart';

/// Supplier Edit profile fields: the contact person, business address and
/// preferred language, then the business details on file (read-only).
class SupplierProfileForm extends StatelessWidget {
  final SupplierEditProfileController controller;

  const SupplierProfileForm({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final profile = c.profile;
    return Column(
      children: [
        FormSectionCard(
          title: 'Contact person',
          subtitle: 'The person Banij deals with.',
          icon: Icons.person_outline_rounded,
          children: [
            LabeledFormField(
              label: 'Contact person name *',
              isLast: true,
              field: FormTextInput(
                controller: c.contactPersonController,
                hint: 'e.g. Mohammad Rahim',
                icon: Icons.person_outline_rounded,
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        FormSectionCard(
          title: 'Business address',
          subtitle: 'Your registered business address.',
          icon: Icons.location_on_outlined,
          children: [
            LabeledFormField(
              label: 'Address *',
              isLast: true,
              field: FormTextInput(
                controller: c.businessAddressController,
                hint: 'House, road, area, city',
                icon: Icons.home_work_outlined,
                maxLines: 3,
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        FormSectionCard(
          title: 'Preferred language',
          subtitle: 'For notifications and messages from Banij.',
          icon: Icons.translate_rounded,
          children: [
            SegmentedPillTabs(
              tabs: const [
                SegmentedPillTab(label: 'English'),
                SegmentedPillTab(label: 'বাংলা'),
              ],
              selectedIndex: c.locale == 'bn' ? 1 : 0,
              onSelected: (index) => c.selectLocale(index == 1 ? 'bn' : 'en'),
            ),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        FormSectionCard(
          title: 'Business details',
          subtitle: 'On file with Banij.',
          icon: Icons.storefront_outlined,
          children: [
            LabeledFormField(
              label: 'Business name',
              field: FormReadOnlyField(icon: Icons.storefront_outlined, value: profile?.businessName),
            ),
            LabeledFormField(
              label: 'Reference',
              field: FormReadOnlyField(icon: Icons.tag_rounded, value: profile?.reference),
            ),
            LabeledFormField(
              label: 'Email',
              field: FormReadOnlyField(icon: Icons.mail_outline_rounded, value: profile?.email),
            ),
            LabeledFormField(
              label: 'Mobile',
              field: FormReadOnlyField(icon: Icons.phone_iphone_rounded, value: profile?.mobile),
            ),
            LabeledFormField(
              label: 'Trade licence number',
              field: FormReadOnlyField(icon: Icons.description_outlined, value: profile?.tradeLicenceNumber),
            ),
            LabeledFormField(
              label: 'Tax ID (TIN)',
              field: FormReadOnlyField(icon: Icons.receipt_long_outlined, value: profile?.taxIdentificationNumber),
            ),
            const FormFieldNote(text: 'These details can\'t be changed here.'),
          ],
        ),
      ],
    );
  }
}
