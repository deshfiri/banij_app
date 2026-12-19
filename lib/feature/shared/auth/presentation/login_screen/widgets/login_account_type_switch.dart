import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Partner | Supplier segmented control at the top of the sign-in card.
/// Supplier signs in through the supplier login and opens the supplier
/// sign-up; Partner uses the partner ones.
class LoginAccountTypeSwitch extends StatelessWidget {
  final bool isSupplier;
  final ValueChanged<bool> onChanged;

  const LoginAccountTypeSwitch({super.key, required this.isSupplier, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppColorsTheme.inputFill(context) : primaryOrange.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              icon: Icons.handshake_outlined,
              label: 'role_partner'.tr,
              selected: !isSupplier,
              onTap: () => onChanged(false),
            ),
          ),
          UIHelper.horizontalSpace(4.w),
          Expanded(
            child: _Segment(
              icon: Icons.storefront_outlined,
              label: 'role_supplier'.tr,
              selected: isSupplier,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

/// One option: a raised white chip with orange icon and dark label when
/// selected, muted and flat otherwise.
class _Segment extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: selected ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: 40.h,
          decoration: BoxDecoration(
            color: selected ? (isDark ? darkSurfaceRaised : Colors.white) : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            // A hairline edge lifts the selected tab off the dark track.
            border: isDark && selected ? Border.all(color: Colors.white.withValues(alpha: 0.10)) : null,
            boxShadow: selected
                ? [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.07), blurRadius: 6.r, offset: const Offset(0, 2))]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16.sp, color: selected ? primaryOrange : muted),
              UIHelper.horizontalSpace(6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppColorsTheme.textMainColor(context) : muted,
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
