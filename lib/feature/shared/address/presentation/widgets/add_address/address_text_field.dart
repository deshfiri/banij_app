import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import 'address_field_decoration.dart';

/// Rounded text field with an orange leading icon and orange focus ring.
class AddressTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final TextInputAction? textInputAction;

  const AddressTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
      maxLines: maxLines,
      minLines: 1,
      textInputAction: textInputAction ?? (maxLines > 1 ? TextInputAction.newline : TextInputAction.next),
      textCapitalization: keyboardType == TextInputType.text ? TextCapitalization.words : TextCapitalization.none,
      cursorColor: primaryOrange,
      style: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMainColor(context)),
      decoration: addressFieldDecoration(context, hint: hint, icon: icon),
    );
  }
}
