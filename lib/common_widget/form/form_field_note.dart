import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color.dart';
import '../../helpers/ui_helpers.dart';

/// A short hint under a field: small icon and text, in orange when
/// [highlighted] (something to notice), muted otherwise.
class FormFieldNote extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool highlighted;

  const FormFieldNote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? primaryOrange : AppColorsTheme.textMutedColor(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.h),
          child: Icon(icon, size: 14.sp, color: color),
        ),
        UIHelper.horizontalSpace(6.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: color, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
