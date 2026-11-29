import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_shell.dart';
import '../../../../constants/color.dart';

/// One glass metric card in the dashboard hero ("Wallet balance").
class DashboardHeroMetric {
  final String title;
  final String value;
  /// Single-colour PNG (tinted to the theme) or, when null, [icon].
  final String? iconAsset;
  final IconData icon;
  final VoidCallback? onTap;

  const DashboardHeroMetric({
    required this.title,
    required this.value,
    this.iconAsset,
    this.icon = Icons.account_balance_wallet_rounded,
    this.onTap,
  });
}

/// Part of the day for the dashboard greeting, with its translation key and
/// icon: sunrise, sun, moon behind clouds, crescent moon.
enum GreetingPeriod {
  morning('greeting_morning', Icons.wb_twilight_rounded),
  afternoon('greeting_afternoon', Icons.wb_sunny_rounded),
  evening('greeting_evening', Icons.nights_stay_rounded),
  night('greeting_night', Icons.bedtime_rounded);

  final String labelKey;
  final IconData icon;

  const GreetingPeriod(this.labelKey, this.icon);

  /// From the API's period when it names one, else from the local time
  /// ([now], for tests): 5–12 morning, 12–17 afternoon, 17–21 evening,
  /// otherwise night.
  static GreetingPeriod resolve(String? period, {DateTime? now}) {
    final p = (period ?? '').toLowerCase();
    if (p.contains('morning')) return morning;
    if (p.contains('afternoon') || p.contains('noon')) return afternoon;
    if (p.contains('evening')) return evening;
    if (p.contains('night')) return night;
    final hour = (now ?? DateTime.now()).hour;
    if (hour >= 5 && hour < 12) return morning;
    if (hour >= 12 && hour < 17) return afternoon;
    if (hour >= 17 && hour < 21) return evening;
    return night;
  }
}

/// Hero at the top of the user and supplier dashboards, in the brand
/// gradient (orange in light mode, navy in dark): a top bar (menu, logo,
/// notifications with the real unread count, initials avatar), the greeting
/// or title with a status pill coloured by the account's standing, and two
/// glass metric cards.
class DashboardHeroHeader extends StatelessWidget {
  /// Greeting above the title ("☀ Good morning,"); optional.
  final GreetingPeriod? greeting;
  final String title;
  final String? statusLabel;

  /// API tone / status used to colour the status pill.
  final String? statusTone;
  final int unreadCount;

  /// Name used for the avatar initials (person icon when empty).
  final String avatarName;
  final List<DashboardHeroMetric> metrics;
  final VoidCallback? onMenu;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  const DashboardHeroHeader({
    super.key,
    this.greeting,
    required this.title,
    required this.statusLabel,
    required this.statusTone,
    required this.unreadCount,
    required this.avatarName,
    required this.metrics,
    required this.onMenu,
    required this.onNotifications,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);

    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeroTopBar(
            onMenu: onMenu ?? () {},
            unreadCount: unreadCount,
            onNotifications: onNotifications,
            avatarName: avatarName,
            onProfile: onProfile,
          ),
          SizedBox(height: 10 * scale),
          _greetingRow(context, scale),
          SizedBox(height: 12 * scale),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < metrics.length; i++) ...[
                  if (i > 0) SizedBox(width: 10 * scale),
                  Expanded(child: _MetricCard(metric: metrics[i])),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Compact greeting block: the animated time-of-day icon spanning two
  /// lines — "Good morning," with the status pill, then the full name
  /// (wrapping to a second line instead of being cut off).
  Widget _greetingRow(BuildContext context, double scale) {
    final hasStatus = statusLabel != null && statusLabel!.trim().isNotEmpty;
    return Row(
      children: [
        if (greeting != null) ...[
          _GreetingIcon(period: greeting!, scale: scale),
          SizedBox(width: 10 * scale),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (greeting != null || hasStatus)
                Row(
                  children: [
                    Expanded(
                      child: greeting == null
                          ? const SizedBox.shrink()
                          : Text(
                              greeting!.labelKey.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13 * scale,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                    ),
                    if (hasStatus) ...[
                      SizedBox(width: 8 * scale),
                      HeroStatusPill(label: statusLabel!, tone: statusTone),
                    ],
                  ],
                ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20 * scale,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Time-of-day icon beside the greeting, styled like the metric tiles
/// (white tile + orange icon on the orange hero, orange tile + white icon
/// on the navy hero), with a soft pulsing glow and a gentle loop per period:
/// the sunrise floats up and down, the sun slowly turns, the moons rock.
/// Pops in on first show; stays still when the system asks for reduced
/// motion.
class _GreetingIcon extends StatefulWidget {
  final GreetingPeriod period;
  final double scale;

  const _GreetingIcon({required this.period, required this.scale});

  @override
  State<_GreetingIcon> createState() => _GreetingIconState();
}

class _GreetingIconState extends State<_GreetingIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _loop.stop();
      _loop.value = 0;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = widget.scale;
    final tile = 34 * scale;
    final glowColor = isDark ? primaryOrange : Colors.white;

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (context, pop, child) => Transform.scale(scale: pop, child: child),
        child: AnimatedBuilder(
          animation: _loop,
          builder: (context, _) {
            final t = _loop.value;
            final wave = math.sin(2 * math.pi * t); // -1..1
            final pulse = (1 + wave) / 2; // 0..1
            return Container(
              width: tile,
              height: tile,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark ? null : Colors.white,
                gradient: isDark ? const LinearGradient(colors: [secondaryOrange, primaryOrange]) : null,
                borderRadius: BorderRadius.circular(11 * scale),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: (isDark ? 0.3 : 0.35) + 0.25 * pulse),
                    blurRadius: 8 + 8 * pulse,
                    spreadRadius: 1.5 * pulse,
                  ),
                ],
              ),
              child: _animatedIcon(t, wave, isDark),
            );
          },
        ),
      ),
    );
  }

  Widget _animatedIcon(double t, double wave, bool isDark) {
    final icon = Icon(
      widget.period.icon,
      size: 21 * widget.scale,
      color: isDark ? Colors.white : primaryOrange,
    );
    switch (widget.period) {
      case GreetingPeriod.morning:
        // Sunrise: rises and settles.
        return Transform.translate(offset: Offset(0, 1.6 * widget.scale * wave), child: icon);
      case GreetingPeriod.afternoon:
        // Sun: one ray-step (1/8 turn) per loop, so the turn is seamless.
        return Transform.rotate(angle: t * math.pi / 4, child: icon);
      case GreetingPeriod.evening:
        return Transform.rotate(angle: 0.12 * wave, child: icon);
      case GreetingPeriod.night:
        return Transform.rotate(
          angle: 0.16 * wave,
          child: Transform.scale(scale: 1 + 0.06 * wave, child: icon),
        );
    }
  }
}

/// Compact glass card on one row: themed icon tile, title over the value
/// (which scales down instead of truncating) and a chevron when tappable.
class _MetricCard extends StatelessWidget {
  final DashboardHeroMetric metric;

  const _MetricCard({required this.metric});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = heroScale(context);
    final radius = BorderRadius.circular(16);
    // Light hero (orange): white tile with an orange icon. Dark hero (navy):
    // orange tile with a white icon, so the brand colour still shows.
    final iconColor = isDark ? Colors.white : primaryOrange;
    final iconSize = 16 * scale;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: metric.onTap,
        borderRadius: radius,
        child: Ink(
          padding: EdgeInsets.fromLTRB(10 * scale, 8 * scale, 6 * scale, 8 * scale),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: isDark ? 0.10 : 0.24),
                Colors.white.withValues(alpha: isDark ? 0.04 : 0.12),
              ],
            ),
            borderRadius: radius,
            border: Border.all(color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.32)),
          ),
          child: Row(
            children: [
              Container(
                width: 30 * scale,
                height: 30 * scale,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark ? null : Colors.white,
                  gradient: isDark ? const LinearGradient(colors: [secondaryOrange, primaryOrange]) : null,
                  borderRadius: BorderRadius.circular(9 * scale),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? primaryOrange : Colors.black).withValues(alpha: isDark ? 0.3 : 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: metric.iconAsset != null
                    ? Image.asset(metric.iconAsset!, width: iconSize, height: iconSize, color: iconColor)
                    : Icon(metric.icon, size: iconSize, color: iconColor),
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5 * scale,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    SizedBox(height: 2 * scale),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        metric.value.isEmpty ? '—' : metric.value,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 15.5 * scale,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (metric.onTap != null)
                Icon(Icons.chevron_right_rounded, size: 16 * scale, color: Colors.white.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}
