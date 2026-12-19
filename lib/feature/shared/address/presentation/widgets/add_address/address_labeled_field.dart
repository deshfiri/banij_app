import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../helpers/ui_helpers.dart';
import 'address_field_label.dart';

/// Label, small gap, then [field]. Adds bottom spacing unless [isLast].
class AddressLabeledField extends StatelessWidget {
  final String label;
  final Widget field;
  final bool isLast;

  const AddressLabeledField({super.key, required this.label, required this.field, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AddressFieldLabel(label),
          UIHelper.verticalSpace(6.h),
          field,
        ],
      ),
    );
  }
}
