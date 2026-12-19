import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/hero_shell.dart';
import '../../../../../common_widget/tab_hero_header.dart';
import '../../../../../networks/api_access.dart';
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

        return TabHeroHeader(
          title: displayName,
          subtitle: email,
          leading: HeroAvatar(
            name: displayName,
            size: TabHeroHeader.leadingSize,
          ),
          trailing: status == null || status.isEmpty
              ? null
              : HeroStatusPill(
                  label: status.toLowerCase().tr.capitalizeFirst ?? status,
                  tone: status,
                ),
          onBack: onBack,
          onOpenDrawer: onOpenDrawer,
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
