import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/hero_shell.dart';
import '../../../../../common_widget/tab_hero_header.dart';
import '../../../../../networks/api_access.dart';
import '../../../../supplier/account/presentation/widgets/supplier_identity_builder.dart';
import '../../../dashboard/model/current_user_model.dart';

/// Account tab header: the shared [TabHeroHeader] (same size as the
/// Finance and Business tabs) showing the profile — avatar, full name,
/// email and account status. A partner's comes from `/auth/me`; a
/// supplier's ([isSupplier]) from the supplier profile and account, so it
/// shows the name saved in Edit profile. Back replaces the menu when the
/// screen was pushed; no top-bar avatar since this is the profile itself.
class AccountHeroHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onOpenDrawer;
  final bool isSupplier;

  /// Partner: used when the current-user stream has no data yet.
  final String fallbackName;
  final String fallbackEmail;

  const AccountHeroHeader({
    super.key,
    required this.fallbackName,
    required this.fallbackEmail,
    this.isSupplier = false,
    this.onBack,
    this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    if (isSupplier) {
      return SupplierIdentityBuilder(
        builder: (context, identity) => _header(
          name: identity.name,
          email: identity.email,
          statusLabel: identity.statusLabel,
          statusTone: identity.statusTone,
        ),
      );
    }
    return StreamBuilder(
      stream: currentUserRxObj.getCurrentUserData,
      builder: (context, snapshot) {
        final user = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data : null;
        final status = user?.businessAccount?.status;
        return _header(
          name: _firstNonEmpty([user?.name, fallbackName]),
          email: _firstNonEmpty([user?.email, fallbackEmail]),
          statusLabel: status == null || status.isEmpty ? null : status.toLowerCase().tr.capitalizeFirst ?? status,
          statusTone: status,
        );
      },
    );
  }

  Widget _header({String? name, String? email, String? statusLabel, String? statusTone}) {
    final displayName = name ?? 'account'.tr;
    return TabHeroHeader(
      title: displayName,
      subtitle: email,
      leading: HeroAvatar(name: name ?? '', size: TabHeroHeader.leadingSize),
      trailing: statusLabel == null ? null : HeroStatusPill(label: statusLabel, tone: statusTone),
      onBack: onBack,
      onOpenDrawer: onOpenDrawer,
    );
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}
