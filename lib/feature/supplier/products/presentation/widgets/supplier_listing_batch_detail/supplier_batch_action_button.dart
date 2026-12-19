import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// An outlined batch action ("Add product", "Archive batch"): orange, or
/// neutral when [outlined].
class SupplierBatchActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool outlined;

  const SupplierBatchActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: outlined
          ? AppColorsTheme.textMainColor(context)
          : primaryOrange,
      minimumSize: Size(0, 44.h),
      side: BorderSide(
        color: outlined
            ? AppColorsTheme.borderColor(context)
            : primaryOrange.withValues(alpha: 0.55),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
    );
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18.sp),
      label: Text(
        label,
        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800),
      ),
      style: style,
    );
  }
}
