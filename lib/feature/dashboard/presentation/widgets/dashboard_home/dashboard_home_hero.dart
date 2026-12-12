import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/hero_page_header.dart';
import '../../../../../common_widget/hero_shell.dart';
import '../../../../../constants/color.dart';
import '../dashboard_hero_header.dart' show GreetingPeriod;

/// The partner home's hero: menu, logo and bell on top, then the greeting
/// with the account's name (a verified tick beside it while the account is
/// in good standing, the status pill otherwise), then [body] (the balance
/// panel). Ends in the rounded top of the page sheet.
class DashboardHomeHero extends StatelessWidget {
  final GreetingPeriod? greeting;
  final String title;
  final String? statusLabel;
  final String? statusTone;
  final int unreadCount;

  /// Name used for the avatar initial (person icon when empty).
  final String avatarName;
  final Widget body;
  final VoidCallback? onMenu;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  const DashboardHomeHero({
    super.key,
    this.greeting,
    required this.title,
    required this.statusLabel,
    required this.statusTone,
    required this.unreadCount,
    required this.avatarName,
    required this.body,
    required this.onMenu,
    required this.onNotifications,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);

    return HeroSurface(
      sheetBelow: true,
      colors: AppColorsTheme.homeHeroGradient(context),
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
          SizedBox(height: 20 * scale),
          _GreetingRow(
            greeting: greeting,
            title: title,
            statusLabel: statusLabel,
            statusTone: statusTone,
            avatarName: avatarName,
            onProfile: onProfile,
          ),
          SizedBox(height: 22 * scale),
          body,
        ],
      ),
    );
  }
}

/// Avatar, "Good morning," and the name with a chevron ("App Dev >"), then
/// the verified tick or, for any other standing, the status pill.
class _GreetingRow extends StatelessWidget {
  final GreetingPeriod? greeting;
  final String title;
  final String? statusLabel;
  final String? statusTone;
  final String avatarName;
  final VoidCallback onProfile;

  const _GreetingRow({
    required this.greeting,
    required this.title,
    required this.statusLabel,
    required this.statusTone,
    required this.avatarName,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final label = statusLabel?.trim() ?? '';
    final verified = label.isNotEmpty && HeroStatusPill.toneColor(statusTone) == successGreen;

    return Row(
      children: [
        _Avatar(name: avatarName, onTap: onProfile),
        SizedBox(width: 12 * scale),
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
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.92),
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
                          fontSize: 17.5 * scale,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 2 * scale),
                    Icon(Icons.chevron_right_rounded, size: 20 * scale, color: Colors.white.withValues(alpha: 0.9)),
                    if (verified) ...[
                      SizedBox(width: 4 * scale),
                      _VerifiedBadge(label: label),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (label.isNotEmpty && !verified) ...[
          SizedBox(width: 8 * scale),
          HeroStatusPill(label: label, tone: statusTone),
        ],
      ],
    );
  }
}

/// White circle with the name's first letter in brand orange.
class _Avatar extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const _Avatar({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? null : trimmed.characters.first.toUpperCase();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42 * scale,
        height: 42 * scale,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: initial == null
            ? Icon(Icons.person_rounded, color: primaryOrange, size: 22 * scale)
            : Text(
                initial,
                style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.w600, color: primaryOrange),
              ),
      ),
    );
  }
}

/// Green tick on a pale ring; [label] ("Active") is its tooltip and
/// screen-reader text.
class _VerifiedBadge extends StatelessWidget {
  final String label;

  const _VerifiedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Container(
          width: 17 * scale,
          height: 17 * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), shape: BoxShape.circle),
          child: Icon(Icons.check_circle_rounded, size: 14 * scale, color: successGreen),
        ),
      ),
    );
  }
}
