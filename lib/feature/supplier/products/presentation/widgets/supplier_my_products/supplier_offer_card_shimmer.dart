import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// Placeholder for one offer card while My products loads.
class SupplierOfferCardShimmer extends StatelessWidget {
  const SupplierOfferCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 174.h,
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(20.r),
      ),
    );
  }
}
