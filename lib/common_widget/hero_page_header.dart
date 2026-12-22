import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../constants/image_const.dart';
import 'hero_shell.dart';
import 'hero_style.dart';

/// Size factor for hero headers: 1.0 on a 390-wide phone, a little smaller
/// on small phones and capped on tablets, so headers stay proportionate
/// instead of scaling with the full screen width.
double heroScale(BuildContext context) =>
    (MediaQuery.sizeOf(context).width / 390).clamp(0.92, 1.12);

/// Horizontal padding for hero content: 16 on phones; on tablets, enough to
/// centre a 720px column (matches the page bodies).
double heroSidePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width > _kHeroMaxContentWidth + 40
      ? (width - _kHeroMaxContentWidth) / 2
      : 16.0;
}

/// Content width cap on tablets; matches the 720px page bodies.
const double _kHeroMaxContentWidth = 720;

/// Height of [HeroPageHeader]'s fixed title block at [scale]: one title
/// line, a gap and two subtitle lines at the user's text size, plus a
/// little room for font line-box rounding.
double _heroTitleBlockHeight(BuildContext context, double scale) {
  final textScaler = MediaQuery.textScalerOf(context);
  return textScaler.scale(_kHeroTitleSize * scale) * 1.25 + 4 + textScaler.scale(_kHeroSubtitleSize * scale) * 1.4 * 2 + 6;
}

/// Height of a [HeroPageHeader] below the status bar (without a `bottom`):
/// padding, top bar, gap and title block. The tab heroes size themselves to
/// it, so every screen's header is the same size (the dashboards aside).
double heroPageContentHeight(BuildContext context) {
  final scale = heroScale(context);
  return _kHeroTopPadding +
      _kHeroTopBarHeight * scale +
      _kHeroGap * scale +
      _heroTitleBlockHeight(context, scale) +
      _kHeroBottomPadding;
}

// The header's measurements (unscaled), shared by [heroPageContentHeight]
// and [HeroPageHeader] so the two always agree.
const double _kHeroTopPadding = 4;
const double _kHeroTopBarHeight = 44;
const double _kHeroGap = 8;
const double _kHeroBottomPadding = 16;
const double _kHeroTitleSize = 20;
const double _kHeroSubtitleSize = 12;

/// The standard header for every screen except the dashboards, for both
/// roles, in the partner dashboard's look ([HeroStyle]): deep orange (the
/// near-black page with a warm glow in dark mode); a top bar with the
/// rounded-square back button, the white Banij logo beside it and an
/// optional [trailing] action; then the [title]
/// (with an optional [badge]) and up to two lines of [subtitle]; the page
/// sheet's rounded top below.
///
/// The title block has a fixed height, so every header is the same size
/// whatever the subtitle length. [bottom] (e.g. a search row) is added
/// below it on screens that need one.
class HeroPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Right side of the top bar: a [HeroActionButton], [HeroIconButton] or
  /// [HeroCountPill].
  final Widget? trailing;

  /// Small widget beside the title (e.g. a status pill).
  final Widget? badge;
  final Widget? bottom;
  final VoidCallback? onBack;

  /// Left button icon (back arrow by default), e.g. a home icon.
  final IconData? leadingIcon;
  final String? leadingTooltip;

  /// Optional fixed scale for screens that need a consistent header size.
  final double? scaleOverride;

  /// False hides the left button (e.g. the sign-in screen, which is the
  /// first page of its stack).
  final bool showLeading;

  const HeroPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.badge,
    this.bottom,
    this.onBack,
    this.leadingIcon,
    this.leadingTooltip,
    this.scaleOverride,
    this.showLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    final scale = scaleOverride ?? heroScale(context);
    final back = HeroIconButton(
      icon: leadingIcon ?? Icons.arrow_back_rounded,
      tooltip: leadingTooltip ?? MaterialLocalizations.of(context).backButtonTooltip,
      onTap: onBack ?? () => Navigator.maybePop(context),
    );
    final logo = Image.asset(
      whiteLogo,
      height: 28 * scale,
      width: 96 * scale,
      fit: BoxFit.contain,
      alignment: Alignment.centerLeft,
    );

    // [HeroSurface] adds its own top and bottom padding; these make up the
    // rest of the header's padding.
    return HeroSurface(
      child: Padding(
        padding: const EdgeInsets.only(
          top: _kHeroTopPadding - HeroSurface.topPadding,
          bottom: _kHeroBottomPadding - HeroSurface.bottomPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar: back · logo · action.
            SizedBox(
              height: _kHeroTopBarHeight * scale,
              child: Row(
                children: [
                  if (showLeading) ...[back, SizedBox(width: 14 * scale)],
                  logo,
                  const Spacer(),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            SizedBox(height: _kHeroGap * scale),
            _titleBlock(context, scale),
            if (bottom != null) ...[SizedBox(height: 14 * scale), bottom!],
          ],
        ),
      ),
    );
  }

  /// Fixed-height title block, contents centred in it: the semi-bold title
  /// (like the dashboard's) with its [badge], then up to two lines of
  /// [subtitle].
  Widget _titleBlock(BuildContext context, double scale) {
    return SizedBox(
      height: _heroTitleBlockHeight(context, scale),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: _kHeroTitleSize * scale,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                badge!,
              ],
            ],
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: _kHeroSubtitleSize * scale,
                height: 1.4,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// White pill action for the hero top bar ("+ Top Up", "Add", "Request").
class HeroActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const HeroActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 36 * scale,
          padding: EdgeInsets.symmetric(horizontal: 12 * scale),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16 * scale, color: primaryOrange),
              SizedBox(width: 5 * scale),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5 * scale,
                  fontWeight: FontWeight.w800,
                  color: primaryOrange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small translucent pill for use on the hero gradient (e.g. "8 modules").
class HeroCountPill extends StatelessWidget {
  final String label;

  const HeroCountPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 11 * scale,
        vertical: 6 * scale,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11 * scale,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Rounded-square translucent icon button for the hero gradient (40px),
/// with an optional count badge. Also the header's back button. On the
/// dark header it is a quieter tile with a hairline border.
class HeroIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  final String? tooltip;

  const HeroIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = heroScale(context);
    final size = 40 * scale;
    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12 * scale),
      side: BorderSide(color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.22)),
    );
    final button = Material(
      color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.18),
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white, size: 20 * scale),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        tooltip == null ? button : Tooltip(message: tooltip!, child: button),
        if (badgeCount > 0)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryOrange, width: 1.2),
              ),
              child: Text(
                badgeCount > 9 ? '9+' : '$badgeCount',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: primaryOrange,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
