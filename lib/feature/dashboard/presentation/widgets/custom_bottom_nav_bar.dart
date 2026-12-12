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

/// Full-width bottom bar on the card surface with a hairline top border:
/// Dashboard and Finance, the orange quick-action circle in the middle,
/// then Business (Operations for suppliers) and Account. The active tab
/// shows its filled icon and label in brand orange.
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

    Widget tab(_NavTab t) => Expanded(
      child: _NavItem(tab: t, isActive: currentIndex == t.index, onTap: () => onTap(t.index)),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        border: Border(
          top: BorderSide(color: isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.18)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 12.r,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Row(
              children: [
                ..._leftTabs.map(tab),
                Expanded(
                  child: Center(
                    child: _QuickActionButton(
                      icon: isSupplier ? null : Icons.add_circle_outline_rounded,
                      semanticLabel: (isSupplier ? 'Quick action' : 'security').tr,
                      onTap: () => onTap(quickActionIndex),
                    ),
                  ),
                ),
                tab(isSupplier ? _operationsTab : _businessTab),
                tab(_accountTab),
              ],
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
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w500, color: color),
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

  const _QuickActionButton({required this.onTap, this.icon, required this.semanticLabel});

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
          gradient: const LinearGradient(
            colors: [primaryOrange, secondaryOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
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
