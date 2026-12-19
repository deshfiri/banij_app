import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color.dart';

/// Field label; a trailing ` *` is drawn in orange to mark required fields.
class FormFieldLabel extends StatelessWidget {
  final String text;

  const FormFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final isRequired = text.endsWith('*');
    final label = isRequired ? text.substring(0, text.length - 1).trimRight() : text;
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: primaryOrange),
            ),
        ],
      ),
      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context)),
    );
  }
}
