import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/address_form_controller.dart';
import 'address_form_section.dart';
import 'address_labeled_field.dart';
import 'address_text_field.dart';

/// "Contact": who to reach at the address (name and mobile).
class AddressContactSection extends StatelessWidget {
  const AddressContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AddressFormController>();

    return AddressFormSection(
      title: 'Contact',
      subtitle: 'Who should we reach at this address?',
      icon: Icons.person_outline_rounded,
      children: [
        AddressLabeledField(
          label: 'Contact Name *',
          field: AddressTextField(
            controller: controller.nameController,
            hint: 'e.g. Mohammad Rahim',
            icon: Icons.person_outline_rounded,
          ),
        ),
        AddressLabeledField(
          label: 'Contact Mobile *',
          isLast: true,
          field: AddressTextField(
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
