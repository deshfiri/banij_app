import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../constants/color.dart';
import '../constants/image_const.dart';
import 'hero_page_header.dart';

/// Building blocks shared by the dashboard hero and the tab heroes
/// (Finance, Business, Account) so every tab has the same frame, top bar,
/// tiles and pills in light and dark.

/// Gradient frame of a tab / dashboard hero: brand gradient (orange in
/// light mode, navy in dark), rounded bottom, soft shadow, two decorative
/// circles, light status-bar icons and the standard side padding.
///
/// With [sheetBelow] the hero instead runs [sheetRadius] further down and
/// is cut away there by the rounded top of the page below, so the page
/// reads as a sheet laid over the hero (the dashboard home).
class HeroSurface extends StatelessWidget {
  final Widget child;
  final bool sheetBelow;

  /// Gradient colours; [AppColorsTheme.heroGradient] when null.
  final List<Color>? colors;

  const HeroSurface({super.key, required this.child, this.sheetBelow = false, this.colors});

  /// Space above and below the content, inside the safe area.
  static const double topPadding = 2;
  static const double bottomPadding = 14;

  /// Top-corner radius of the [sheetBelow] page, unscaled.
  static const double sheetRadius = 30;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = heroScale(context);
    final side = heroSidePadding(context);
    final sheet = sheetBelow ? sheetRadius * scale : 0.0;

    final surface = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors ?? AppColorsTheme.heroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: sheetBelow ? null : const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: sheetBelow
            ? null
            : [
                BoxShadow(
                  color: isDark ? Colors.black.withValues(alpha: 0.35) : primaryOrange.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Stack(
        children: [
          Positioned(top: -60, right: -40, child: _circle(180 * scale, 0.08)),
          Positioned(bottom: 30 + sheet, left: -50, child: _circle(120 * scale, 0.06)),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, topPadding, side, bottomPadding + sheet),
              child: child,
            ),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: sheetBelow ? ClipPath(clipper: _SheetTopClipper(sheet), child: surface) : surface,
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

/// The hero's outline above a page sheet whose rounded top corners
/// ([radius]) start [radius] above the hero's bottom: only the two corner
/// pieces beside the sheet reach the bottom edge.
class _SheetTopClipper extends CustomClipper<Path> {
  final double radius;

  const _SheetTopClipper(this.radius);

  @override
  Path getClip(Size size) {
    final r = radius;
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..arcToPoint(Offset(w - r, h - r), radius: Radius.circular(r), clockwise: false)
      ..lineTo(r, h - r)
      ..arcToPoint(Offset(0, h), radius: Radius.circular(r), clockwise: false)
      ..close();
  }

  @override
  bool shouldReclip(_SheetTopClipper oldClipper) => oldClipper.radius != radius;
}

/// Top bar of the tab / dashboard heroes, always 44 (scaled) tall: back or
/// menu on the left, the white logo centred, the bell with the unread
/// count and (when [onProfile] is set) the initials avatar on the right.
///
/// With [logoBesideLeading] (the dashboard home) the logo sits right after
/// the menu button and the buttons are rounded squares.
class HeroTopBar extends StatelessWidget {
  final VoidCallback? onMenu;

  /// Shown instead of the menu button when set.
  final VoidCallback? onBack;
  final int unreadCount;
  final VoidCallback onNotifications;
  final String avatarName;

  /// Null hides the avatar (e.g. on the Account tab itself).
  final VoidCallback? onProfile;
  final bool logoBesideLeading;

  const HeroTopBar({
    super.key,
    this.onMenu,
    this.onBack,
    required this.unreadCount,
    required this.onNotifications,
    this.avatarName = '',
    this.onProfile,
    this.logoBesideLeading = false,
  });

  static double heightOf(BuildContext context) => 44 * heroScale(context);

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final square = logoBesideLeading;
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
      alignment: logoBesideLeading ? Alignment.centerLeft : Alignment.center,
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

    if (logoBesideLeading) {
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
