import 'package:flutter/material.dart';

// Primary Brand Colors
const Color lightBackground = Color(0xFFFFFFFF);

// Dark theme (the sign-in design): a near-black page, cards one step
// lighter with a soft hairline border, raised elements one more step up and
// text fields recessed below the card. Neutral greys with a cool hint;
// orange stays the only accent.
const Color darkBackground = Color(0xFF07090D);
const Color darkSurface = Color(0xFF0E1117);
const Color darkSurfaceRaised = Color(0xFF141922);
const Color darkInputFill = Color(0xFF0A0C11);
const Color darkShimmerBase = Color(0xFF12151D);
const Color darkShimmerHighlight = Color(0xFF1C222E);

// Form controls (switches, checkboxes, radios) in their "off" state, so
// they stay visible on dark cards.
const Color darkControlOutline = Color(0xFF3F4654);
const Color darkSwitchTrackOff = Color(0xFF1F242F);
const Color darkSwitchThumbOff = Color(0xFF94A3B8);
const Color lightControlOutline = Color(0xFFCBD5E1);

const Color cardBorderColor = Color(0xFFE2E8F0);
const Color darkCardBorderColor = Color(0x14FFFFFF);

/// The floating bottom bar's panel in dark mode.
const Color darkNavBarColor = Color(0xFF11141C);

const Color inputFillColor = Color(0xFFFFFFFF);
const Color lightSurface = Color(0xFFFFFFFF);
const Color lightSurfaceRaised = Color(0xFFF8FAFC);

/// Dark card surface (kept under its old name; `AppColorsTheme.cardBg`).
const Color darkInputFillColor = darkSurface;

const Color primaryOrange = Color(0xFFFD6B04);
const Color secondaryOrange = Color(0xFFFF8A3D);

const Color textMain = Color(0xFF0F172A);
const Color darkTextMain = Color(0xFFF8FAFC);

const Color textMuted = Color(0xFF64748B);
const Color darkTextMuted = Color(0xFF94A3B8);

// System Status & Module Accent Colors
const Color successGreen = Color(0xFF10B981);
const Color successGreenDark = Color(0xFF059669);
const Color successGreenLight = Color(0xFFD1FAE5);

const Color infoBlue = Color(0xFF0284C7);
const Color infoBlueLight = Color(0xFFEDF6FF);

const Color warningYellow = Color(0xFFD97706);
const Color warningYellowLight = Color(0xFFFEF3C7);

const Color errorRed = Color(0xFFDC2626);
const Color errorRedLight = Color(0xFFFEE2E2);

const Color purpleAccent = Color(0xFF8B5CF6);
const Color purpleAccentLight = Color(0xFFF7F0FF);

// Brand panels in dark mode (balance and summary cards, profile cover…):
// a warm ember fading into charcoal, so they stand out from the near-black
// page like the sign-in screen's glow.
const Color heroDarkStart = Color(0xFF2C1A0C);
const Color heroDarkEnd = Color(0xFF12141C);

// Page headers in dark mode are the page itself (so the header and the page
// below read as one surface) with this warm orange glow in the top corner.
const Color heroBandDarkGlow = Color(0x2EFD6B04);

// Dashboard home hero in light mode: bright orange top-left deepening to
// red-orange bottom-right.
const Color heroHomeStart = Color(0xFFFF7E1A);
const Color heroHomeEnd = Color(0xFFFF5600);

// Payment Brand Colors
const Color bkashPink = Color(0xFFE2136E);
const Color nagadRed = Color(0xFFED1C24);

class AppColorsTheme {
  static Color background(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkBackground : Colors.white;
  }

  /// Screen (page) colour for both roles: white in light mode, the dark
  /// page in dark mode.
  static Color pageBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) return darkBackground;
    return Colors.white;
  }

  static Color cardBg(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkInputFillColor : lightSurface;
  }

  static Color innerCardBg(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkSurfaceRaised : lightSurfaceRaised;
  }

  /// Text-field fill: white in light mode, a recessed tone in dark mode so a
  /// field still reads as a field on a card.
  static Color inputFill(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkInputFill : lightSurface;
  }

  /// Outline of an unchecked checkbox / unselected radio.
  static Color controlOutline(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkControlOutline : lightControlOutline;
  }

  /// Loading-shimmer colours that sit naturally on the page.
  static Color shimmerBase(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkShimmerBase : const Color(0xFFE0E0E0);
  }

  static Color shimmerHighlight(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkShimmerHighlight : const Color(0xFFF5F5F5);
  }

  static Color borderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkCardBorderColor : cardBorderColor;
  }

  static Color textMainColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkTextMain : textMain;
  }

  /// Orange in light mode, warm ember in dark mode.
  static List<Color> heroGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const [heroDarkStart, heroDarkEnd] : const [primaryOrange, secondaryOrange];
  }

  /// Dashboard home hero gradient in light mode: bright orange top-left
  /// deepening to red-orange bottom-right; warm ember in dark mode.
  static List<Color> homeHeroGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const [heroDarkStart, heroDarkEnd] : const [heroHomeStart, heroHomeEnd];
  }

  static Color textMutedColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkTextMuted : textMuted;
  }
}
