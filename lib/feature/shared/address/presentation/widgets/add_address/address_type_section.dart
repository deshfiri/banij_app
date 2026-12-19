import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/address_form_controller.dart';
import 'address_form_section.dart';
import 'address_type_chips.dart';

/// "Address Type": Business / Operational / Shipping.
class AddressTypeSection extends StatelessWidget {
  const AddressTypeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AddressFormController>();

    return AddressFormSection(
      title: 'Address Type',
      icon: Icons.category_outlined,
      children: [
        AddressTypeChips(
          types: controller.addressTypes,
          selectedType: controller.selectedType,
          onSelected: controller.selectType,
        ),
      ],
    );
  }
}
