import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// The rounded, orange-edged card behind the listing request's sections.
BoxDecoration supplierListingDetailCardDecoration(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: AppColorsTheme.cardBg(context),
    borderRadius: BorderRadius.circular(18.r),
    border: Border.all(
      color: isDark
          ? darkCardBorderColor
          : primaryOrange.withValues(alpha: 0.20),
    ),
  );
}
