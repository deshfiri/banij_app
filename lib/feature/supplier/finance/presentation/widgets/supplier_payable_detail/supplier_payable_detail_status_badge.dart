import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// The colour of a payable status tone; muted for an unknown one.
Color supplierPayableDetailStatusColor(BuildContext context, String tone) {
  switch (tone.toLowerCase()) {
    case 'success':
    case 'positive':
    case 'settled':
      return successGreen;
    case 'warning':
    case 'pending':
      return warningYellow;
    case 'danger':
    case 'error':
    case 'negative':
      return errorRed;
    case 'info':
      return infoBlue;
    default:
      return AppColorsTheme.textMutedColor(context);
  }
}

/// The status pill on the payable's hero card: [label] in [color] on white.
class SupplierPayableDetailStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const SupplierPayableDetailStatusBadge({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
