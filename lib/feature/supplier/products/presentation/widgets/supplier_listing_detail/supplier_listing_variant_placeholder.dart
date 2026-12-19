import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// An empty tile standing in for the variations of a request that has none.
class SupplierListingVariantPlaceholder extends StatelessWidget {
  const SupplierListingVariantPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72.h,
      decoration: BoxDecoration(
        color: AppColorsTheme.background(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
    );
  }
}
