import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_shell.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../networks/api_access.dart';
import '../../../../providers/notification_provider.dart';
import '../../../dashboard/model/current_user_model.dart';

/// Account tab header: the shared [TabHeroHeader] (same size as the
/// Finance and Business tabs) showing the profile — initials avatar, full
/// name, email and account status. Back replaces the menu when the screen
/// was pushed; no top-bar avatar since this is the profile itself.
class AccountHeroHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onOpenDrawer;

  /// Used when the current-user stream has no data yet.
  final String fallbackName;
  final String fallbackEmail;

  const AccountHeroHeader({
    super.key,
    required this.fallbackName,
    required this.fallbackEmail,
    this.onBack,
    this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: currentUserRxObj.getCurrentUserData,
      builder: (context, snapshot) {
        final user = snapshot.data is CurrentUserModel
            ? (snapshot.data as CurrentUserModel).data
            : null;
        final name = _firstNonEmpty([user?.name, fallbackName]);
        final email = _firstNonEmpty([user?.email, fallbackEmail]);
        final status = user?.businessAccount?.status;
        final displayName = name ?? 'account'.tr;
        final unreadCount = context.select<NotificationProvider, int>(
          (p) => p.unreadCount,
        );

        return HeroSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeroTopBar(
                onMenu: onOpenDrawer,
                onBack: onBack,
                unreadCount: unreadCount,
                onNotifications: () =>
                    Navigator.pushNamed(context, Routes.notificationScreen),
                avatarName: displayName,
              ),
              SizedBox(height: 12.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: HeroAvatar(name: displayName, size: 60),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 19.sp,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (email != null) ...[
                          SizedBox(height: 3.h),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white.withValues(alpha: 0.86),
                            ),
                          ),
                        ],
                        if (status != null && status.isNotEmpty) ...[
                          SizedBox(height: 7.h),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: HeroStatusPill(
                              label:
                                  status.toLowerCase().tr.capitalizeFirst ??
                                  status,
                              tone: status,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}
