import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../constants/color.dart';
import '../constants/image_const.dart';
import 'hero_page_header.dart';
import 'hero_style.dart';

/// Building blocks shared by the dashboard hero and the tab heroes
/// (Finance, Business, Account) so every tab has the same frame, top bar,
/// tiles and pills in light and dark.

/// Gradient frame of a tab / dashboard hero: brand gradient, two
/// decorative circles, light status-bar icons and the standard side
/// padding.
///
/// Partners ([HeroStyle.partner]) get the dashboard look: a square bottom
/// whose corners curve down around the rounded top of the page below, so
/// the page reads as a sheet laid over the header. The corners are painted
/// just below the header and take no layout space. Suppliers keep the
/// rounded bottom and soft shadow.
class HeroSurface extends StatelessWidget {
  final Widget child;

  /// Sheet bottom; follows the role when null.
  final bool? sheetBelow;

  /// Gradient colours; [HeroStyle.gradient] when null.
  final List<Color>? colors;

  const HeroSurface({super.key, required this.child, this.sheetBelow, this.colors});

  /// Space above and below the content, inside the safe area.
  static const double topPadding = 2;
  static const double bottomPadding = 14;

  /// Radius of the page sheet's top corners, unscaled.
  static const double sheetRadius = 30;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = heroScale(context);
    final side = heroSidePadding(context);
    final sheet = sheetBelow ?? HeroStyle.partner;
    final gradient = colors ?? HeroStyle.gradient(context);
    final body = Stack(
      children: [
        Positioned(top: -60, right: -40, child: _circle(180 * scale, 0.08)),
        Positioned(bottom: 30, left: -50, child: _circle(120 * scale, 0.06)),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, topPadding, side, bottomPadding),
            child: child,
          ),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: sheet
          ? CustomPaint(
              painter: _SheetHeroPainter(colors: gradient, radius: sheetRadius * scale),
              child: SizedBox(width: double.infinity, child: body),
            )
          : Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withValues(alpha: 0.35) : primaryOrange.withValues(alpha: 0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: body,
            ),
    );
  }

  static Widget _circle(double size, double alpha) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
        ),
      );
}

/// The header's gradient over its own box plus, just below it, the two
/// corner pieces beside the page sheet's rounded top ([radius]), in the
/// same gradient so they read as part of the header.
class _SheetHeroPainter extends CustomPainter {
  final List<Color> colors;
  final double radius;

  const _SheetHeroPainter({required this.colors, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final r = radius;
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    final outline = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h + r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r), clockwise: false)
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h + r), radius: Radius.circular(r), clockwise: false)
      ..close();
    canvas.drawPath(outline, paint);
  }

  @override
  bool shouldRepaint(_SheetHeroPainter oldDelegate) =>
      oldDelegate.radius != radius || !listEquals(oldDelegate.colors, colors);
}

/// Top bar of the tab / dashboard heroes, always 44 (scaled) tall: back or
/// menu on the left, the white logo centred, the bell with the unread
/// count and (when [onProfile] is set) the initials avatar on the right.
///
/// Partners ([HeroStyle.partner]) get the dashboard layout: the logo right
/// after the menu / back button, and rounded-square buttons.
class HeroTopBar extends StatelessWidget {
  final VoidCallback? onMenu;

  /// Shown instead of the menu button when set.
  final VoidCallback? onBack;
  final int unreadCount;
  final VoidCallback onNotifications;
  final String avatarName;

  /// Null hides the avatar (e.g. on the Account tab itself).
  final VoidCallback? onProfile;

  /// Dashboard layout; follows the role when null.
  final bool? logoBesideLeading;

  const HeroTopBar({
    super.key,
    this.onMenu,
    this.onBack,
    required this.unreadCount,
    required this.onNotifications,
    this.avatarName = '',
    this.onProfile,
    this.logoBesideLeading,
  });

  static double heightOf(BuildContext context) => 44 * heroScale(context);

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final logoStart = logoBesideLeading ?? HeroStyle.partner;
    final square = logoStart;
    final leading = onBack != null
        ? HeroIconButton(icon: Icons.arrow_back_rounded, tooltip: 'back'.tr, onTap: onBack!, square: square)
        : (onMenu != null
            ? HeroIconButton(icon: Icons.menu_rounded, tooltip: 'menu'.tr, onTap: onMenu!, square: square)
            : null);
    final logo = Image.asset(
      whiteLogo,
      height: 28 * scale,
      width: 98 * scale,
      fit: BoxFit.contain,
      alignment: logoStart ? Alignment.centerLeft : Alignment.center,
    );
    final trailing = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeroIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'notifications'.tr,
          badgeCount: unreadCount,
          onTap: onNotifications,
          square: square,
        ),
        if (onProfile != null) ...[
          SizedBox(width: 8 * scale),
          HeroAvatar(name: avatarName, onTap: onProfile),
        ],
      ],
    );

    if (logoStart) {
      return SizedBox(
        height: heightOf(context),
        child: Row(
          children: [
            if (leading != null) ...[leading, SizedBox(width: 14 * scale)],
            logo,
            const Spacer(),
            trailing,
          ],
        ),
      );
    }

    return SizedBox(
      height: heightOf(context),
      child: Stack(
        alignment: Alignment.center,
        children: [
          logo,
          if (leading != null) Align(alignment: Alignment.centerLeft, child: leading),
          Align(alignment: Alignment.centerRight, child: trailing),
        ],
      ),
    );
  }
}

/// White circle with the person's initials (person icon when unknown):
/// orange text on the orange hero, navy text on the navy hero.
class HeroAvatar extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;

  /// Unscaled diameter (40 in the top bar).
  final double size;

  const HeroAvatar({super.key, required this.name, this.onTap, this.size = 40});

  /// "Rahim Uddin" → "RU", "mr" → "M", "" → "".
  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = heroScale(context);
    final diameter = size * scale;
    final foreground = isDark ? heroDarkStart : primaryOrange;
    final initials = initialsOf(name);

    final avatar = Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, color: foreground, size: diameter * 0.5)
          : Text(
              initials,
              style: TextStyle(fontSize: diameter * 0.34, fontWeight: FontWeight.w900, color: foreground),
            ),
    );
    if (onTap == null) return avatar;
    return Tooltip(
      message: 'profile'.tr,
      child: GestureDetector(onTap: onTap, child: avatar),
    );
  }
}

/// Brand icon tile on the hero: white tile with an orange icon on the
/// orange hero, orange gradient tile with a white icon on the navy hero.
class HeroIconTile extends StatelessWidget {
  final IconData icon;

  /// Unscaled tile size; the icon is about 55% of it.
  final double size;

  const HeroIconTile({super.key, required this.icon, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tile = size * heroScale(context);
    return Container(
      width: tile,
      height: tile,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? null : Colors.white,
        gradient: isDark ? const LinearGradient(colors: [secondaryOrange, primaryOrange]) : null,
        borderRadius: BorderRadius.circular(tile * 0.3),
        boxShadow: [
          BoxShadow(
            color: (isDark ? primaryOrange : Colors.black).withValues(alpha: isDark ? 0.35 : 0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: tile * 0.55, color: isDark ? Colors.white : primaryOrange),
    );
  }
}

/// White pill for an account status: green tick for good standing,
/// coloured dot otherwise ("● Pending").
class HeroStatusPill extends StatelessWidget {
  final String label;

  /// API tone or status word, mapped by [toneColor].
  final String? tone;

  const HeroStatusPill({super.key, required this.label, this.tone});

  /// Status colour from API tone / status words.
  static Color toneColor(String? tone) {
    final t = (tone ?? '').toLowerCase();
    if (RegExp('danger|error|reject|suspend|block|inactive|expire|fail').hasMatch(t)) return errorRed;
    if (RegExp('warn|pending|review|attention|incomplete|draft').hasMatch(t)) return warningYellow;
    if (t.contains('info')) return infoBlue;
    return successGreen;
  }

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final color = toneColor(tone);
    final good = color == successGreen;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9 * scale, vertical: 4 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (good)
            Icon(Icons.verified_rounded, size: 12 * scale, color: color)
          else
            Container(
              width: 7 * scale,
              height: 7 * scale,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          SizedBox(width: 5 * scale),
          Text(
            label,
            style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w800, color: Color.lerp(color, Colors.black, 0.3)),
          ),
        ],
      ),
    );
  }
}
