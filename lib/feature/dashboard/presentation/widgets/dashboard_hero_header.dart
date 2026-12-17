import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_shell.dart';
import '../../../../constants/color.dart';

/// One glass metric card in the dashboard hero ("Wallet balance").
class DashboardHeroMetric {
  final String title;
  final String value;
  final String? subtitle;
  /// Single-colour PNG (tinted to the theme) or, when null, [icon].
  final String? iconAsset;
  final IconData icon;
  final VoidCallback? onTap;

  const DashboardHeroMetric({
    required this.title,
    required this.value,
    this.subtitle,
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

class DashboardHeroHeader extends StatelessWidget {
  final GreetingPeriod? greeting;
  final String title;
  final String? statusLabel;

  final String? statusTone;
  final int unreadCount;

  /// Name used for the avatar initials (person icon when empty).
  final String avatarName;

  /// Shown two to a row below the greeting; ignored when [body] is set.
  final List<DashboardHeroMetric> metrics;

  /// Content below the greeting in place of [metrics] (e.g. a balance
  /// panel).
  final Widget? body;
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
    this.metrics = const [],
    this.body,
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
            logoBesideLeading: true,
          ),
          SizedBox(height: 10 * scale),
          _greetingRow(context, scale),
          SizedBox(height: 12 * scale),
          body ?? _metricGrid(scale),
        ],
      ),
    );
  }

  /// [metrics] two to a row, each pair the same height.
  Widget _metricGrid(double scale) {
    return Column(
      children: [
        for (var rowStart = 0; rowStart < metrics.length; rowStart += 2) ...[
          if (rowStart > 0) SizedBox(height: 8 * scale),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _MetricCard(metric: metrics[rowStart])),
                if (rowStart + 1 < metrics.length) ...[
                  SizedBox(width: 10 * scale),
                  Expanded(child: _MetricCard(metric: metrics[rowStart + 1])),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Greeting block matching screenshot: circular user avatar + "Good morning,"
  /// + user name with right chevron ("Md Hira >") on left, status pill on right.
  Widget _greetingRow(BuildContext context, double scale) {
    final hasStatus = statusLabel != null && statusLabel!.trim().isNotEmpty;
    return Row(
      children: [
        _HeroAvatar(name: avatarName, scale: scale, onTap: onProfile),
        SizedBox(width: 10 * scale),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (greeting != null)
                Text(
                  greeting!.labelKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5 * scale,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              InkWell(
                onTap: onProfile,
                borderRadius: BorderRadius.circular(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18 * scale,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 4 * scale),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20 * scale,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (hasStatus) ...[
          SizedBox(width: 8 * scale),
          HeroStatusPill(label: statusLabel!, tone: statusTone),
        ],
      ],
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  final String name;
  final double scale;
  final VoidCallback onTap;

  const _HeroAvatar({
    required this.name,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? null : name.trim().characters.first.toUpperCase();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44 * scale,
        height: 44 * scale,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: initial == null
            ? Icon(Icons.person_rounded, color: primaryOrange, size: 24 * scale)
            : Text(
                initial,
                style: TextStyle(
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.w900,
                  color: primaryOrange,
                ),
              ),
      ),
    );
  }
}

class _MetricCard extends StatefulWidget {
  final DashboardHeroMetric metric;

  const _MetricCard({required this.metric});

  @override
  State<_MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<_MetricCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = heroScale(context);
    final radius = BorderRadius.circular(16.r);
    const cardColor = Color(0xFFDE7D10);
    final iconSize = 16 * scale;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: metric.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.fromLTRB(12 * scale, 9 * scale, 8 * scale, 9 * scale),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      cardColor.withValues(alpha: 0.38),
                      cardColor.withValues(alpha: 0.20),
                    ]
                  : [
                      cardColor,
                      const Color(0xFFF98E16),
                    ],
            ),
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.25 : 0.48),
              width: 1.w,
            ),
            boxShadow: [
              BoxShadow(
                color: cardColor.withValues(alpha: isDark ? 0.25 : (_isPressed ? 0.2 : 0.35)),
                blurRadius: _isPressed ? 6 * scale : 10 * scale,
                offset: Offset(0, _isPressed ? 2 : 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32 * scale,
                height: 32 * scale,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: metric.iconAsset != null
                    ? Image.asset(metric.iconAsset!, width: iconSize, height: iconSize, color: cardColor)
                    : Icon(metric.icon, size: iconSize, color: cardColor),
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
                        color: Colors.white.withValues(alpha: 0.92),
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
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (metric.subtitle != null && metric.subtitle!.isNotEmpty) ...[
                      SizedBox(height: 2 * scale),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              metric.subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5 * scale,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 11 * scale,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (metric.onTap != null) ...[
                SizedBox(width: 2 * scale),
                Icon(Icons.chevron_right_rounded, size: 16 * scale, color: Colors.white.withValues(alpha: 0.85)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
