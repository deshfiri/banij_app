import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../constants/image_const.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../partner/finance/presentation/invoices_receipts_screen.dart';
import '../../../../partner/dashboard/presentation/all_modules_screen.dart';
import '../../../../partner/dashboard/presentation/orders_screen.dart';
import '../../../../partner/dashboard/presentation/products_screen.dart';
import '../../../../partner/dashboard/presentation/website_screen.dart';
import 'accent_strip_card.dart';
import 'dashboard_card_decoration.dart';

/// "Quick Access" header plus the Products / Orders / Finance / My Website
/// shortcut tiles wrapped inside a clean dashboard card container.
class QuickAccessSectionWidget extends StatelessWidget {
  const QuickAccessSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      QuickAccessTile(
        title: 'hub_products'.tr,
        iconAsset: productIcon,
        onTap: () =>
            ProductsScreen.open(context, 'hub_products'.tr, isCatalog: true),
      ),
      QuickAccessTile(
        title: 'hub_orders'.tr,
        iconAsset: cartIconAsset,
        onTap: () => OrdersScreen.open(context, 'hub_all_orders'.tr),
      ),
      QuickAccessTile(
        title: 'finance'.tr,
        iconAsset: financeIconAsset,
        onTap: () =>
            InvoicesReceiptsScreen.open(context, initialTab: 'Invoices'),
      ),
      QuickAccessTile(
        title: 'hub_my_websites'.tr,
        iconAsset: websiteIconAsset,
        onTap: () => WebsiteScreen.open(context),
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardSectionHeader(
            title: 'Quick Access'.tr,
            actionLabel: 'See All'.tr,
            onAction: () => AllModulesScreen.open(context),
          ),
          UIHelper.verticalSpace(5.h),
          AccentStripCard(
            radius: DashboardCardDecoration.homeRadius,
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
            child: Row(
              children: [
                for (final tile in tiles)
                  Expanded(
                    child: tile,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const DashboardSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    const actionColor = primaryOrange;

    return Row(
      children: [
        Container(
          width: 4.w,
          height: 17.h,
          decoration: BoxDecoration(
            color: primaryOrange,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: AppColorsTheme.textMainColor(context),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w500,
                      color: actionColor,
                    ),
                  ),
                  UIHelper.horizontalSpace(2.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: actionColor,
                    size: 14.sp,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One shortcut: an orange icon in a soft orange circle, its title below.
/// Shared by the partner and supplier dashboards and their tool grids.
class QuickAccessTile extends StatefulWidget {
  final String title;

  /// Single-colour PNG tinted orange; [icon] is drawn when null.
  final String? iconAsset;
  final IconData? icon;
  final VoidCallback? onTap;

  const QuickAccessTile({
    super.key,
    required this.title,
    this.iconAsset,
    this.icon,
    this.onTap,
  }) : assert(iconAsset != null || icon != null, 'Give an iconAsset or an icon');

  @override
  State<QuickAccessTile> createState() => _QuickAccessTileState();
}

class _QuickAccessTileState extends State<QuickAccessTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 2.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.all(9.w),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColorsTheme.innerCardBg(context)
                      : primaryOrange.withValues(alpha: _isPressed ? 0.22 : 0.12),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryOrange.withValues(
                        alpha: isDark ? 0.2 : (_isPressed ? 0.18 : 0.08),
                      ),
                      blurRadius: _isPressed ? 4.r : 8.r,
                      offset: Offset(0, _isPressed ? 1 : 3),
                    ),
                  ],
                ),
                child: widget.iconAsset != null
                    ? Image.asset(
                        widget.iconAsset!,
                        width: 22.w,
                        height: 22.w,
                        fit: BoxFit.contain,
                        color: primaryOrange,
                        colorBlendMode: BlendMode.srcIn,
                      )
                    : Icon(widget.icon, size: 22.w, color: primaryOrange),
              ),
              UIHelper.verticalSpace(6.h),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grid of [QuickAccessTile]s housed inside a single brand card container.
class QuickAccessGrid extends StatelessWidget {
  final List<QuickAccessTile> tiles;
  final EdgeInsetsGeometry? padding;

  const QuickAccessGrid({super.key, required this.tiles, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(8.w),
      decoration: DashboardCardDecoration.home(context, radius: 22),
      child: GridView.builder(
        padding: EdgeInsets.only(top: 10.h),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 0.w,
          mainAxisSpacing: 0.h,
          mainAxisExtent: 100.h,
        ),
        itemCount: tiles.length,
        itemBuilder: (_, index) => tiles[index],
      ),
    );
  }
}
