import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import 'drawer/drawer_menu_config.dart';
import 'drawer/drawer_menu_tile.dart';
import 'drawer/drawer_profile_header.dart';
import 'drawer/logout_confirmation_dialog.dart';
import '../../../../../common_widget/hero_style.dart';

/// Navigation drawer with full primary orange gradient background theme.
class SupplierDrawerWidget extends StatelessWidget {
  final String activeDrawerItem;
  final ValueChanged<String> onItemSelect;
  final VoidCallback onCloseDrawer;

  /// Supplier drawer: leaves out the partner-only items.
  final bool isSupplier;

  const SupplierDrawerWidget({
    super.key,
    required this.activeDrawerItem,
    required this.onItemSelect,
    required this.onCloseDrawer,
    this.isSupplier = false,
  });

  void _onItemTap(BuildContext context, DrawerMenuItem item) {
    onItemSelect(item.id);
    onCloseDrawer();
    if (item.routeName != null) {
      Navigator.pushNamed(context, item.routeName!, arguments: item.arguments);
    }
  }

  void _onLogoutTap(BuildContext context) {
    onCloseDrawer();
    LogoutConfirmationDialog.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      elevation: 0,
      width: math.min(300.0, MediaQuery.sizeOf(context).width * 0.82),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24.r)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        // Dark mode: the card surface with the headers' warm glow in the
        // top corner, rather than a full-height brand panel.
        decoration: BoxDecoration(
          gradient: isDark
              ? RadialGradient(
                  center: Alignment.topRight,
                  radius: 1.2,
                  colors: [Color.alphaBlend(heroBandDarkGlow, darkSurface), darkSurface],
                  stops: const [0, 0.55],
                )
              : LinearGradient(
                  colors: HeroStyle.gradient(context),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DrawerProfileHeader(),
                UIHelper.verticalSpace(20.h),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (final section in DrawerMenuConfig.sections) ...[
                        DrawerSectionLabel(title: section.titleKey.tr),
                        for (final item in section.items)
                          if (!(isSupplier && item.partnerOnly))
                            DrawerMenuTile(
                              icon: item.icon,
                              title: item.titleKey.tr,
                              isSelected: item.id == activeDrawerItem,
                              onTap: () => _onItemTap(context, item),
                            ),
                        UIHelper.verticalSpace(14.h),
                      ],
                    ],
                  ),
                ),
                Divider(color: Colors.white.withValues(alpha: 0.25), height: 20.h),
                DrawerMenuTile(
                  icon: Icons.logout_rounded,
                  title: 'logout'.tr,
                  style: DrawerTileStyle.danger,
                  onTap: () => _onLogoutTap(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
