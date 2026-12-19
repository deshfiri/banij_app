import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// A red-tinted note above the offers when reloading them failed.
class SupplierStockErrorBanner extends StatelessWidget {
  final String message;

  const SupplierStockErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: errorRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: errorRed.withValues(alpha: 0.25)),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: AppColorsTheme.textMainColor(context),
          fontSize: 11.sp,
        ),
      ),
    );
  }
}
