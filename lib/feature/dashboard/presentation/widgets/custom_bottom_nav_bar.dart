import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../constants/image_const.dart';

/// One tab in [CustomBottomNavBar].
class _NavTab {
  final int index;
  final String labelKey;
  final String? icon;
  final String? activeIcon;
  final IconData? iconData;
  final IconData? activeIconData;

  const _NavTab(this.index, this.labelKey, {this.icon, this.activeIcon, this.iconData, this.activeIconData});
}

/// Floating Glassmorphism Bottom Navigation Bar with solid crisp background surface,
/// floating stadium pill shape, orange glass border, soft active tab glass pills,
/// and an unclipped floating liquid center action button.
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  /// Supplier bar: index 3 is "Operations" (truck) instead of "Business".
  final bool isSupplier;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isSupplier = false,
  });

  static const int quickActionIndex = 2;

  static const List<_NavTab> _leftTabs = [
    _NavTab(0, 'dashboard', icon: navHomeIcon, activeIcon: navHomeActiveIcon),
    _NavTab(1, 'finance', icon: navFinanceIcon, activeIcon: navFinanceActiveIcon),
  ];

  static const _businessTab = _NavTab(3, 'business', icon: navBusinessIcon, activeIcon: navBusinessActiveIcon);
  static const _operationsTab = _NavTab(
    3,
    'operations',
    iconData: Icons.local_shipping_outlined,
    activeIconData: Icons.local_shipping_rounded,
  );
  static const _accountTab = _NavTab(4, 'account', icon: navAccountIcon, activeIcon: navAccountActiveIcon);

  static const List<String> _allIconAssets = [
    navHomeIcon,
    navHomeActiveIcon,
    navFinanceIcon,
    navFinanceActiveIcon,
    navBusinessIcon,
    navBusinessActiveIcon,
    navAccountIcon,
    navAccountActiveIcon,
    navPlusIcon,
  ];

  static void _precacheIcons(BuildContext context) {
    for (final asset in _allIconAssets) {
      precacheImage(AssetImage(asset), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    _precacheIcons(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navRadius = BorderRadius.circular(40.r);

    Widget tab(_NavTab t) => Expanded(
      child: _NavItem(tab: t, isActive: currentIndex == t.index, onTap: () => onTap(t.index)),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
        child: SizedBox(
          height: 70.h,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Solid Crisp Background Bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 60.h,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColorsTheme.cardBg(context),
                    borderRadius: navRadius,
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF374151)
                          : primaryOrange.withValues(alpha: 0.22),
                      width: 1.2.w,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.35 : 0.08,
                        ),
                        blurRadius: 16.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.fromLTRB(6.w, 3.h, 6.w, 3.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ..._leftTabs.map(tab),
                      const Expanded(child: SizedBox.shrink()),
                      tab(isSupplier ? _operationsTab : _businessTab),
                      tab(_accountTab),
                    ],
                  ),
                ),
              ),

              // Unclipped Floating Center Quick Action Button (Settings / Plus)
              Positioned(
                top: 0,
                child: _QuickActionButton(
                  icon: isSupplier ? null : Icons.settings_rounded,
                  semanticLabel: (isSupplier ? 'Quick action' : 'security').tr,
                  onTap: () => onTap(quickActionIndex),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _NavTab tab;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({required this.tab, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = AppColorsTheme.textMutedColor(context);
    final activeColor = primaryOrange;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: EdgeInsets.fromLTRB(isActive ? 10.w : 6.w, 4.h, isActive ? 10.w : 6.w, 3.h),
          decoration: BoxDecoration(
            color: isActive
                ? (isDark
                    ? primaryOrange.withValues(alpha: 0.22)
                    : primaryOrange.withValues(alpha: 0.12))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22.r),
            border: isActive
                ? Border.all(
                    color: primaryOrange.withValues(alpha: isDark ? 0.35 : 0.22),
                    width: 1.w,
                  )
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: tab.iconData != null
                      ? Icon(
                          isActive ? (tab.activeIconData ?? tab.iconData) : tab.iconData,
                          key: ValueKey(isActive),
                          size: 20.w,
                          color: isActive ? activeColor : inactiveColor,
                        )
                      : Image.asset(
                          isActive ? tab.activeIcon! : tab.icon!,
                          key: ValueKey(isActive),
                          width: 19.w,
                          height: 19.w,
                          color: isActive ? activeColor : inactiveColor,
                          excludeFromSemantics: true,
                        ),
                ),
                SizedBox(height: 2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Text(
                    tab.labelKey.tr,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
                      color: isActive ? activeColor : inactiveColor,
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isActive ? 16.w : 0,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: isActive ? activeColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData? icon;
  final String semanticLabel;

  const _QuickActionButton({required this.onTap, this.icon, required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 52.r,
        height: 52.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [primaryOrange, secondaryOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: isDark ? const Color(0xFF0F172A) : Colors.white,
            width: 3.5.w,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: 0.5),
              blurRadius: 16.r,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: icon != null
            ? Icon(icon, size: 24.w, color: Colors.white, semanticLabel: semanticLabel)
            : Image.asset(
                navPlusIcon,
                width: 20.w,
                height: 20.w,
                color: Colors.white,
                semanticLabel: semanticLabel,
              ),
      ),
    );
  }
}
