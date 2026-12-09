import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import 'product_list_type.dart';

/// All Products / My Products: two equal segments styled with capsule gradient pill.
class ProductTypeTabBar extends StatelessWidget {
  final ProductListType selectedType;
  final ValueChanged<ProductListType> onSelected;

  const ProductTypeTabBar({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 50.h,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppColorsTheme.innerCardBg(context) : const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : primaryOrange.withValues(alpha: 0.22),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final type in ProductListType.values)
            Expanded(
              child: _ProductTypeTab(
                type: type,
                isSelected: type == selectedType,
                onTap: () => onSelected(type),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductTypeTab extends StatelessWidget {
  final ProductListType type;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProductTypeTab({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? Colors.white : AppColorsTheme.textMainColor(context);
    final radius = BorderRadius.circular(18.r);

    return Semantics(
      button: true,
      selected: isSelected,
      label: type.labelKey.tr,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(colors: [primaryOrange, secondaryOrange])
                : null,
            borderRadius: radius,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryOrange.withValues(alpha: 0.35),
                      blurRadius: 10.r,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                type.icon,
                size: 16.sp,
                color: isSelected ? Colors.white : primaryOrange,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  type.labelKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
