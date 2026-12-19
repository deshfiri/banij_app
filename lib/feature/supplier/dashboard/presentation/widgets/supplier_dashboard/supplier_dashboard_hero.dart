import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../constants/image_const.dart';
import '../../../../../shared/auth/model/response_model.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_hero_header.dart' show GreetingPeriod;
import '../../../../../shared/dashboard/presentation/widgets/dashboard_home/dashboard_balance_panel.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_home/dashboard_home_hero.dart';
import '../../../../account/presentation/widgets/supplier_identity_builder.dart';
import '../../../model/supplier_dashboard_model.dart';

/// The partner home's hero ([DashboardHomeHero] over a
/// [DashboardBalancePanel]) filled from the dashboard summary and the
/// supplier profile: greeting, name, approval status (verified tick or
/// pill), withdrawable balance and settled earnings. Shows [fallbackName]
/// and "—" figures until they load; the name follows Edit profile.
class SupplierDashboardHero extends StatelessWidget {
  /// `GET /supplier/dashboard`: status and money figures.
  final SupplierDashboardSummary? summary;
  final SupplierActivityCounts? counts;

  /// `GET /supplier/auth/me`: name and status tone.
  final SupplierAccountModel? profile;

  /// Name saved at sign-in, shown until the profile arrives.
  final String fallbackName;
  final int unreadCount;
  final VoidCallback onMenu;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  const SupplierDashboardHero({
    super.key,
    required this.summary,
    this.counts,
    required this.profile,
    this.fallbackName = '',
    required this.unreadCount,
    required this.onMenu,
    required this.onNotifications,
    required this.onProfile,
  });

  /// Money from the loaded dashboard (৳0.00 before the supplier is
  /// operational or has a wallet); "—" while loading.
  String _money(SupplierMoney? Function(SupplierDashboardSnapshot s) pick) {
    final summary = this.summary;
    if (summary == null) return '—';
    final snapshot = summary.snapshot;
    return ((snapshot == null ? null : pick(snapshot)) ?? SupplierMoney.zero).display;
  }

  @override
  Widget build(BuildContext context) {
    // The supplier profile's name (current after Edit profile), else the
    // account's, else the one saved at sign-in.
    return SupplierIdentityBuilder(builder: (context, identity) => _buildHero(identity.name ?? fallbackName.trim()));
  }

  Widget _buildHero(String name) {
    // "neutral" has no colour of its own in the pill; read it as info.
    final profileTone = profile?.statusTone == 'neutral' ? 'info' : profile?.statusTone;
    final tone = profileTone ?? summary?.status ?? profile?.status;

    return DashboardHomeHero(
      greeting: GreetingPeriod.resolve(null),
      title: name.isEmpty ? 'supplier_dashboard'.tr : name,
      statusLabel: summary?.statusLabel ?? profile?.statusLabel,
      statusTone: tone,
      unreadCount: unreadCount,
      avatarName: name,
      onMenu: onMenu,
      onNotifications: onNotifications,
      onProfile: onProfile,
      body: DashboardBalancePanel(
        wallet: DashboardBalanceFigure(
          label: 'supplier_withdrawable'.tr,
          value: _money((s) => s.wallet?.availableForWithdrawal),
          caption: 'Available to withdraw'.tr,
          iconAsset: walletIconAsset,
          onTap: onProfile,
        ),
        paid: DashboardBalanceFigure(
          label: 'supplier_settled_earnings'.tr,
          value: _money((s) => s.payables.settled),
          caption: 'Settled payables'.tr,
          iconAsset: paidMediaIconAsset,
          onTap: onProfile,
        ),
      ),
    );
  }
}
