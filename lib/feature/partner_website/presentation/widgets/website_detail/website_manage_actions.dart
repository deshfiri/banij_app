import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// "Manage store": the website administration shortcuts as one grouped
/// list (icon, name, what it does, chevron), like a settings menu.
class WebsiteManageActions extends StatelessWidget {
  final VoidCallback onProducts;
  final VoidCallback onCategories;
  final VoidCallback onOrders;
  final VoidCallback onSettings;
  final VoidCallback onIntegration;

  const WebsiteManageActions({
    super.key,
    required this.onProducts,
    required this.onCategories,
    required this.onOrders,
    required this.onSettings,
    required this.onIntegration,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _ManageItem(Icons.inventory_2_rounded, 'Products'.tr, 'Add, price & publish'.tr, primaryOrange, onProducts),
      _ManageItem(Icons.category_rounded, 'Categories'.tr, 'Organise your store'.tr, infoBlue, onCategories),
      _ManageItem(Icons.receipt_long_rounded, 'Website orders'.tr, 'View website sales'.tr, successGreen, onOrders),
      _ManageItem(Icons.tune_rounded, 'Website settings'.tr, 'Store and sync options'.tr, const Color(0xFF8B5CF6), onSettings),
      _ManageItem(Icons.extension_rounded, 'Integration'.tr, 'Store connection tools'.tr, const Color(0xFF0EA5E9), onIntegration),
    ];
    final radius = BorderRadius.circular(18.r);

    return Container(
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 66.w,
                    endIndent: 16.w,
                    color: AppColorsTheme.borderColor(context),
                  ),
                _ManageRow(item: items[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ManageItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ManageItem(this.icon, this.title, this.subtitle, this.color, this.onTap);
}

class _ManageRow extends StatelessWidget {
  final _ManageItem item;

  const _ManageRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11.r),
              ),
              child: Icon(item.icon, color: item.color, size: 19.sp),
            ),
            UIHelper.horizontalSpace(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                  UIHelper.verticalSpace(2.h),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context)),
                  ),
                ],
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            Icon(Icons.chevron_right_rounded, size: 22.sp, color: AppColorsTheme.textMutedColor(context)),
          ],
        ),
      ),
    );
  }
}
