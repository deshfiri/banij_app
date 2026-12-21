import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/hero_page_header.dart';
import '../../../../../../common_widget/tab_hero_header.dart';

/// Business tab header: the shared [TabHeroHeader] (same size as the
/// Finance and Account tabs) with the business tile and "Workspace" pill.
class BusinessHeroHeader extends StatelessWidget {
  final VoidCallback? onOpenDrawer;
  final VoidCallback onProfileTap;

  const BusinessHeroHeader({super.key, required this.onProfileTap, this.onOpenDrawer});

  @override
  Widget build(BuildContext context) {
    return TabHeroHeader(
      title: 'business'.tr,
      subtitle: 'business_subtitle'.tr,
      icon: Icons.business_center_outlined,
      trailing: HeroCountPill(label: 'Workspace'.tr),
      onOpenDrawer: onOpenDrawer,
      onProfile: onProfileTap,
    );
  }
}
