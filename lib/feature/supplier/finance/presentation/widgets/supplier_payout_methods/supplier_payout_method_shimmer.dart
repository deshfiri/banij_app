import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// Placeholder for one payout method while the methods load.
class SupplierPayoutMethodShimmer extends StatelessWidget {
  const SupplierPayoutMethodShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84.h,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(18.r),
      ),
    );
  }
}
