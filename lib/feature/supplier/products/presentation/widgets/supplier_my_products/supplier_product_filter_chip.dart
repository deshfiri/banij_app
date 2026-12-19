import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// One of the All / Active / Inactive chips above My products.
class SupplierProductFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SupplierProductFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w700,
          color: selected
              ? Colors.white
              : AppColorsTheme.textMainColor(context),
        ),
        selectedColor: primaryOrange,
        backgroundColor: AppColorsTheme.cardBg(context),
        side: BorderSide(
          color: selected ? primaryOrange : AppColorsTheme.borderColor(context),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
