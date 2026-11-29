import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../constants/image_const.dart';
import '../../../../auth/model/response_model.dart';
import '../../../../dashboard/presentation/widgets/dashboard_hero_header.dart';
import '../../../model/supplier_dashboard_model.dart';

/// The shared [DashboardHeroHeader] filled from the supplier profile and
/// wallet: greeting, name, approval status pill, withdrawable balance and
/// settled earnings. Shows [fallbackName] and "—" figures until they load.
class SupplierDashboardHero extends StatelessWidget {
  final SupplierAccountModel? profile;
  final SupplierWalletModel? wallet;

  /// Name saved at sign-in, shown until the profile arrives.
  final String fallbackName;
  final int unreadCount;
  final VoidCallback onMenu;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  const SupplierDashboardHero({
    super.key,
    required this.profile,
    required this.wallet,
    this.fallbackName = '',
    required this.unreadCount,
    required this.onMenu,
    required this.onNotifications,
    required this.onProfile,
  });

  /// Money from a loaded wallet (৳0.00 before its first movement); empty,
  /// shown as "—", while loading or when the wallet failed.
  String _money(SupplierMoney? Function(SupplierWalletModel w) pick) {
    final wallet = this.wallet;
    if (wallet == null) return '';
    return (pick(wallet) ?? SupplierMoney.zero).display;
  }

  @override
  Widget build(BuildContext context) {
    final profileName = (profile?.displayName ?? '').trim();
    final name = profileName.isNotEmpty ? profileName : fallbackName.trim();
    // "neutral" has no colour of its own in the pill; read it as info.
    final tone = profile?.statusTone == 'neutral' ? 'info' : (profile?.statusTone ?? profile?.status);

    return DashboardHeroHeader(
      greeting: GreetingPeriod.resolve(null),
      title: name.isEmpty ? 'supplier_dashboard'.tr : name,
      statusLabel: profile?.statusLabel,
      statusTone: tone,
      unreadCount: unreadCount,
      avatarName: name,
      onMenu: onMenu,
      onNotifications: onNotifications,
      onProfile: onProfile,
      metrics: [
        DashboardHeroMetric(
          title: 'supplier_withdrawable'.tr,
          value: _money((w) => w.balances?.availableForWithdrawal),
          iconAsset: walletIconAsset,
        ),
        DashboardHeroMetric(
          title: 'supplier_settled_earnings'.tr,
          value: _money((w) => w.payables.settled),
          iconAsset: paidMediaIconAsset,
        ),
      ],
    );
  }
}
