import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../constants/image_const.dart';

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

/// The main bottom bar, the same for partners and suppliers: Dashboard and
/// Finance, the raised orange settings button in the middle, then Business
/// (Operations for suppliers) and Account. The active tab shows its filled
/// icon and label in brand orange.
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
            // Room for the settings button, which is drawn above the row.
            child: SizedBox(width: _QuickActionButton.size + _FloatingNavBar.gap * 2),
          ),
        ),
        tab(isSupplier ? _operationsTab : _businessTab),
        tab(_accountTab),
      ],
    );

    return _FloatingNavBar(
      centerButton: _QuickActionButton(
        icon: isSupplier ? Icons.settings_rounded : Icons.language_rounded,
        semanticLabel: (isSupplier ? 'settings' : 'websites').tr,
        onTap: () => onTap(quickActionIndex),
      ),
      child: row,
    );
  }
}

/// The floating bar: a solid rounded panel (card white in light mode, a
/// charcoal panel in dark mode) with a hairline outline and a soft shadow,
/// and [centerButton] sitting in a curved notch cut into the middle of its
/// top edge. The notch follows the button's rounded-square shape with an
/// even gap, so the curve reads clearly in both modes.
class _FloatingNavBar extends StatelessWidget {
  final Widget centerButton;
  final Widget child;

  const _FloatingNavBar({required this.centerButton, required this.child});

  /// How far the settings button rises above the bar.
  static double get rise => 20.r;

  /// Space between the button and the notch's edge.
  static double get gap => 6.r;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final height = 64.h;
    final bottom = math.max(MediaQuery.paddingOf(context).bottom - 8, 12.0);
    final button = _QuickActionButton.size;

    // The bar sits [rise] below the top so the button stays inside this box
    // (and so is tappable all over).
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottom),
      child: SizedBox(
        height: height + rise,
        child: Stack(
          children: [
            Positioned.fill(
              top: rise,
              child: CustomPaint(
                painter: _NotchedBarPainter(
                  color: isDark ? darkNavBarColor : lightSurface,
                  borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : cardBorderColor,
                  shadow: BoxShadow(
                    color: isDark ? Colors.black.withValues(alpha: 0.5) : textMain.withValues(alpha: 0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  cornerRadius: 22.r,
                  notchHalfWidth: button / 2 + gap,
                  notchDepth: button - rise + gap,
                  notchCornerRadius: _QuickActionButton.cornerRadius + gap,
                  shoulderRadius: 10.r,
                ),
              ),
            ),
            Positioned.fill(
              top: rise,
              child: Padding(padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.r), child: child),
            ),
            Positioned(top: 0, left: 0, right: 0, child: Center(child: centerButton)),
          ],
        ),
      ),
    );
  }
}

/// Paints the bar: a rounded rectangle whose top edge dips into a U-shaped
/// notch in the middle (rounded shoulders, rounded bottom corners), with its
/// shadow, fill and hairline outline all following the notch.
class _NotchedBarPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  final BoxShadow shadow;
  final double cornerRadius;
  final double notchHalfWidth;
  final double notchDepth;
  final double notchCornerRadius;
  final double shoulderRadius;

  const _NotchedBarPainter({
    required this.color,
    required this.borderColor,
    required this.shadow,
    required this.cornerRadius,
    required this.notchHalfWidth,
    required this.notchDepth,
    required this.notchCornerRadius,
    required this.shoulderRadius,
  });

  Path _outline(Size size) {
    final w = size.width;
    final h = size.height;
    final r = math.min(cornerRadius, h / 2);
    final cx = w / 2;
    final a = notchHalfWidth;
    final d = notchDepth;
    final s = shoulderRadius;
    final rc = math.min(notchCornerRadius, math.min(a, d - s));

    return Path()
      ..moveTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..lineTo(cx - a - s, 0)
      // Left shoulder, rolling over into the notch.
      ..arcToPoint(Offset(cx - a, s), radius: Radius.circular(s))
      ..lineTo(cx - a, d - rc)
      ..arcToPoint(Offset(cx - a + rc, d), radius: Radius.circular(rc), clockwise: false)
      ..lineTo(cx + a - rc, d)
      ..arcToPoint(Offset(cx + a, d - rc), radius: Radius.circular(rc), clockwise: false)
      ..lineTo(cx + a, s)
      // Right shoulder.
      ..arcToPoint(Offset(cx + a + s, 0), radius: Radius.circular(s))
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outline = _outline(size);
    canvas.drawPath(outline.shift(shadow.offset), shadow.toPaint());
    canvas.drawPath(outline, Paint()..color = color);
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = borderColor,
    );
  }

  @override
  bool shouldRepaint(_NotchedBarPainter old) =>
      old.color != color ||
      old.borderColor != borderColor ||
      old.shadow != shadow ||
      old.cornerRadius != cornerRadius ||
      old.notchHalfWidth != notchHalfWidth ||
      old.notchDepth != notchDepth ||
      old.notchCornerRadius != notchCornerRadius ||
      old.shoulderRadius != shoulderRadius;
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

/// The orange settings button in the middle of the bar: a rounded square
/// sitting in the bar's notch, with an orange glow below and the icon in
/// the page colour.
class _QuickActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String semanticLabel;

  const _QuickActionButton({required this.onTap, required this.icon, required this.semanticLabel});

  static double get size => 48.r;
  static double get cornerRadius => 14.r;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(cornerRadius),
            gradient: const LinearGradient(
              colors: [secondaryOrange, primaryOrange],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(color: primaryOrange.withValues(alpha: 0.4), blurRadius: 14.r, offset: Offset(0, 5.r)),
            ],
          ),
          child: Icon(icon, size: 24.w, color: AppColorsTheme.pageBackground(context)),
        ),
      ),
    );
  }
}
