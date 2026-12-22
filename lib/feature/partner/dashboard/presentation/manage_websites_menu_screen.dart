import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../constants/image_const.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../shared/dashboard/presentation/widgets/tile_section.dart';
import '../../website/presentation/website_products_screen.dart';
import 'website_screen.dart';

/// Manage Website Hub Screen (Opens when tapping the center Web button on the bottom nav bar):
/// Follows the Finance Section card pattern with cards for Manage Website, Website Products, Coupons, Customer Messages, and Content Library.
class ManageWebsitesMenuScreen extends StatelessWidget {
  const ManageWebsitesMenuScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ManageWebsitesMenuScreen()),
    );
  }

  Future<void> _openWebsiteProducts(BuildContext context) async {
    try {
      final response = await websiteRxObj.fetchWebsites();
      final active = (response.data ?? []).where((w) => w.id != null && w.id!.isNotEmpty).firstOrNull;
      if (!context.mounted) return;
      if (active != null) {
        WebsiteProductsScreen.openById(
          context,
          websiteId: active.id!,
          websiteName: active.name ?? 'Website',
        );
      } else {
        WebsiteScreen.open(context);
      }
    } catch (_) {
      if (context.mounted) WebsiteScreen.open(context);
    }
  }

  void _openCoupons(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Coupons management feature coming soon'.tr),
        backgroundColor: primaryOrange,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  void _openCustomerMessages(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Customer Messages feature coming soon'.tr),
        backgroundColor: primaryOrange,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  void _openContentLibrary(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Content Library feature coming soon'.tr),
        backgroundColor: primaryOrange,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tiles = [
      QuickAccessTile(
        title: 'Manage Websites'.tr,
        iconAsset: websiteIconAsset,
        onTap: () => WebsiteScreen.open(context),
      ),
      QuickAccessTile(
        title: 'Website Products'.tr,
        iconAsset: productIcon,
        onTap: () => _openWebsiteProducts(context),
      ),
      QuickAccessTile(
        title: 'Coupons'.tr,
        iconAsset: invoiceIconAsset,
        onTap: () => _openCoupons(context),
      ),
      QuickAccessTile(
        title: 'Customer Messages'.tr,
        iconAsset: myProductsIconAsset,
        onTap: () => _openCustomerMessages(context),
      ),
      QuickAccessTile(
        title: 'Content Library'.tr,
        iconAsset: verificationIconAsset,
        onTap: () => _openContentLibrary(context),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Manage Websites'.tr,
              subtitle: 'Storefronts, Products, Coupons & Messages'.tr,
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 40.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TileSection(
                        title: 'Website Tools'.tr,
                        tiles: tiles,
                      ),
                      UIHelper.verticalSpace(24.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
