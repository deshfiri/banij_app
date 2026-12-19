import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// Placeholder for one card while the payable loads.
class SupplierPayableDetailShimmer extends StatelessWidget {
  const SupplierPayableDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130.h,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(18.r),
      ),
    );
  }
}
