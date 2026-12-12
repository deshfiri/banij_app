import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../feature/dashboard/model/current_user_model.dart';
import '../helpers/all_routes.dart';
import '../networks/api_access.dart';
import '../providers/notification_provider.dart';
import 'hero_page_header.dart';
import 'hero_shell.dart';
import 'hero_style.dart';

/// Header of the bottom-nav tabs (Finance, Business, Account) for both
/// roles. Same frame and top bar as the dashboard (menu or back, logo,
/// bell with the real unread count, initials avatar), then a block of fixed
/// height — icon tile or avatar, title, subtitle (up to two lines) and an
/// optional pill — so every tab's header is exactly the same size whatever
/// its text.
class TabHeroHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Brand icon tile on the left; ignored when [leading] is given.
  final IconData? icon;
  final Widget? leading;

  /// Pill on the right (e.g. [HeroCountPill] or [HeroStatusPill]).
  final Widget? trailing;
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onBack;

  /// Null hides the top-bar avatar (the Account tab itself).
  final VoidCallback? onProfile;

  const TabHeroHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onOpenDrawer,
    this.onBack,
    this.onProfile,
  });

  /// Unscaled size of the leading tile / avatar.
  static const double leadingSize = 44;

  /// Unscaled space between the top bar and the title block.
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final titleSize = 19 * scale;
    final subtitleSize = 12 * scale;
    // Room for one title line and two subtitle lines, at the user's text
    // size, whatever the actual text: the header never changes height.
    final textHeight =
        textScaler.scale(titleSize) * 1.25 + 3 * scale + textScaler.scale(subtitleSize) * 1.35 * 2 + 4;
    // Tall enough that the whole header matches [HeroPageHeader]: a tab and
    // the screens it opens share one header size. The content stays centred.
    final pageHeight = heroPageContentHeight(context) -
        HeroSurface.topPadding -
        HeroSurface.bottomPadding -
        HeroTopBar.heightOf(context) -
        _gap * scale;
    final blockHeight = math.max(math.max(textHeight, leadingSize * scale), pageHeight);
    final unreadCount = context.select<NotificationProvider, int>((p) => p.unreadCount);
    final lead = leading ?? (icon != null ? HeroIconTile(icon: icon!, size: leadingSize) : null);

    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder(
            stream: currentUserRxObj.getCurrentUserData,
            builder: (context, snapshot) {
              final user = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data : null;
              return HeroTopBar(
                onMenu: onOpenDrawer,
                onBack: onBack,
                unreadCount: unreadCount,
                onNotifications: () => Navigator.pushNamed(context, Routes.notificationScreen),
                avatarName: user?.name ?? '',
                onProfile: onProfile,
              );
            },
          ),
          SizedBox(height: _gap * scale),
          SizedBox(
            height: blockHeight,
            child: Row(
              children: [
                if (lead != null) ...[lead, SizedBox(width: 12 * scale)],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // A long title (e.g. "All Modules & Features" on a small
                      // phone) shrinks to fit instead of being cut off; short
                      // ones keep their size.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: titleSize,
                            height: 1.25,
                            fontWeight: HeroStyle.partner ? FontWeight.w600 : FontWeight.w900,
                            letterSpacing: -0.2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                        SizedBox(height: 3 * scale),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: subtitleSize,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[SizedBox(width: 10 * scale), trailing!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
