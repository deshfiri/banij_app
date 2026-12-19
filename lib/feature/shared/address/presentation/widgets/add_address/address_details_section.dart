import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/address_form_controller.dart';
import '../../../../../../common_widget/form/form_section_card.dart';
import '../../../../../../common_widget/form/labeled_form_field.dart';
import '../../../../../../common_widget/form/form_text_input.dart';

/// "Address Details": the detailed address, then landmark and postcode.
class AddressDetailsSection extends StatelessWidget {
  const AddressDetailsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AddressFormController>();
    final landmark = LabeledFormField(
      label: 'Landmark',
      isLast: true,
      field: FormTextInput(
        controller: controller.landmarkController,
        hint: 'e.g. Near City Hospital',
        icon: Icons.near_me_outlined,
      ),
    );
    final postcode = LabeledFormField(
      label: 'Postcode',
      isLast: true,
      field: FormTextInput(
        controller: controller.postcodeController,
        hint: 'e.g. 1207',
        icon: Icons.markunread_mailbox_outlined,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
      ),
    );

    return FormSectionCard(
      title: 'Address Details',
      icon: Icons.home_work_outlined,
      children: [
        LabeledFormField(
          label: 'Detailed Address *',
          field: FormTextInput(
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
