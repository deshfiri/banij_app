import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/address_form_controller.dart';
import 'address_form_section.dart';
import 'address_labeled_field.dart';
import 'address_text_field.dart';

/// "Address Details": the detailed address, then landmark and postcode.
class AddressDetailsSection extends StatelessWidget {
  const AddressDetailsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AddressFormController>();
    final landmark = AddressLabeledField(
      label: 'Landmark',
      isLast: true,
      field: AddressTextField(
        controller: controller.landmarkController,
        hint: 'e.g. Near City Hospital',
        icon: Icons.near_me_outlined,
      ),
    );
    final postcode = AddressLabeledField(
      label: 'Postcode',
      isLast: true,
      field: AddressTextField(
        controller: controller.postcodeController,
        hint: 'e.g. 1207',
        icon: Icons.markunread_mailbox_outlined,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
      ),
    );

    return AddressFormSection(
      title: 'Address Details',
      icon: Icons.home_work_outlined,
      children: [
        AddressLabeledField(
          label: 'Detailed Address *',
          field: AddressTextField(
            controller: controller.detailedAddressController,
            hint: 'e.g. House 42, Road 11, Mohammadpur, Dhaka',
            icon: Icons.location_on_outlined,
            maxLines: 3,
          ),
        ),
        // Side by side when there is room, stacked on narrow phones.
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 320
              ? Column(children: [landmark, UIHelper.verticalSpace(14.h), postcode])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: landmark),
                    UIHelper.horizontalSpace(12.w),
                    Expanded(flex: 2, child: postcode),
                  ],
                ),
        ),
      ],
    );
  }
}
