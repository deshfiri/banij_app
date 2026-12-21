import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/hero_page_header.dart';
import '../../../../../../common_widget/tab_hero_header.dart';

/// Finance tab header: the shared [TabHeroHeader] (same size as the
/// Business and Account tabs) with the wallet tile and "B2B Billing" pill.
class FinanceHeroHeader extends StatelessWidget {
  final VoidCallback? onOpenDrawer;
  final VoidCallback onProfileTap;

  const FinanceHeroHeader({super.key, required this.onProfileTap, this.onOpenDrawer});

  @override
  Widget build(BuildContext context) {
    return TabHeroHeader(
      title: 'finance'.tr,
      subtitle: 'financial_subtitle'.tr,
      icon: Icons.account_balance_wallet_outlined,
      trailing: HeroCountPill(label: 'B2B Billing'.tr),
      onOpenDrawer: onOpenDrawer,
      onProfile: onProfileTap,
    );
  }
}
