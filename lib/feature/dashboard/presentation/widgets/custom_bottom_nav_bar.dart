import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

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

/// The main bottom bar: Dashboard and Finance, the orange quick-action
/// circle in the middle, then Business (Operations for suppliers) and
/// Account. The active tab shows its filled icon and label in brand orange.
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

  /// Bottom padding a tab's scrolling content needs to clear the bar.
  static double contentClearance(BuildContext context) => MediaQuery.paddingOf(context).bottom;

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

    Widget tab(_NavTab t) => Expanded(
      child: _NavItem(tab: t, isActive: currentIndex == t.index, onTap: () => onTap(t.index)),
    );

    final row = Row(
      children: [
        ..._leftTabs.map(tab),
        Expanded(
          child: Center(
            child: _QuickActionButton(
              icon: isSupplier ? null : Icons.settings_rounded,
              semanticLabel: (isSupplier ? 'Quick action' : 'security').tr,
              glassRim: true,
              onTap: () => onTap(quickActionIndex),
            ),
          ),
        ),
        tab(isSupplier ? _operationsTab : _businessTab),
        tab(_accountTab),
      ],
    );

    return _GlassNavBar(activeSlot: currentIndex, slotCount: 5, child: row);
  }
}

/// Floating frosted-glass pill bottom bar without heavy watermark tile behind active slot.
class _GlassNavBar extends StatelessWidget {
  final int activeSlot;
  final int slotCount;
  final Widget child;

  const _GlassNavBar({required this.activeSlot, required this.slotCount, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final height = 64.h;
    final radius = BorderRadius.circular(height / 2);
    final inset = 5.r;
    final bottom = math.max(MediaQuery.paddingOf(context).bottom - 8, 12.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottom),
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.09),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [const Color(0xFF2C2E44).withValues(alpha: 0.82), const Color(0xFF181A2A).withValues(alpha: 0.74)]
                        : [Colors.white.withValues(alpha: 0.88), Colors.white.withValues(alpha: 0.72)],
                  ),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.95),
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Specular highlight along top edge.
                    Positioned(
                      top: 0,
                      left: height / 2,
                      right: height / 2,
                      height: 1.2,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: isDark ? 0.35 : 1),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(inset),
                      child: child,
                    ),
                  ],
                ),
              ),
            ),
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
    final color = isActive ? primaryOrange : AppColorsTheme.textMutedColor(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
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
                        size: 21.w,
                        color: color,
                      )
                    : Image.asset(
                        isActive ? tab.activeIcon! : tab.icon!,
                        key: ValueKey(isActive),
                        width: 20.w,
                        height: 20.w,
                        color: color,
                        excludeFromSemantics: true,
                      ),
              ),
              SizedBox(height: 4.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Text(
                  tab.labelKey.tr,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                    color: color,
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

/// The orange circle in the middle of the bar.
class _QuickActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData? icon;
  final String semanticLabel;
  final bool glassRim;

  const _QuickActionButton({required this.onTap, this.icon, required this.semanticLabel, this.glassRim = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44.r,
        height: 44.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: glassRim ? const [heroHomeStart, heroHomeEnd] : const [primaryOrange, secondaryOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: glassRim
              ? Border.all(
                  color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.3 : 0.85),
                  width: 2,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: 0.35),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: icon != null
            ? Icon(icon, size: 22.w, color: Colors.white, semanticLabel: semanticLabel)
            : Image.asset(
                navPlusIcon,
                width: 18.w,
                height: 18.w,
                color: Colors.white,
                semanticLabel: semanticLabel,
              ),
      ),
    );
  }
}
