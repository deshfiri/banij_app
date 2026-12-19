import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// The colour of a payable status tone; muted for an unknown one.
Color supplierPayableToneColor(BuildContext context, String tone) {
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

/// A payable's status as a tinted pill in [color].
class SupplierPayableStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const SupplierPayableStatusBadge({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.36)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
