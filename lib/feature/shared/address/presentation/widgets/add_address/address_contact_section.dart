import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/address_form_controller.dart';
import '../../../../../../common_widget/form/form_section_card.dart';
import '../../../../../../common_widget/form/labeled_form_field.dart';
import '../../../../../../common_widget/form/form_text_input.dart';

/// "Contact": who to reach at the address (name and mobile).
class AddressContactSection extends StatelessWidget {
  const AddressContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AddressFormController>();

    return FormSectionCard(
      title: 'Contact',
      subtitle: 'Who should we reach at this address?',
      icon: Icons.person_outline_rounded,
      children: [
        LabeledFormField(
          label: 'Contact Name *',
          field: FormTextInput(
            controller: controller.nameController,
            hint: 'e.g. Mohammad Rahim',
            icon: Icons.person_outline_rounded,
          ),
        ),
        LabeledFormField(
          label: 'Contact Mobile *',
          isLast: true,
          field: FormTextInput(
            controller: controller.mobileController,
            hint: '+8801711111111',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
        ),
      ],
    );
  }
}
