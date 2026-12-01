import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// "Manage store": Products and Categories (shown when `can.manage`).
class WebsiteManageActions extends StatelessWidget {
  final VoidCallback onProducts;
  final VoidCallback onCategories;

  const WebsiteManageActions({super.key, required this.onProducts, required this.onCategories});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ActionTile(
              icon: Icons.inventory_2_rounded,
              title: 'Products'.tr,
              subtitle: 'Add, price & publish'.tr,
              onTap: onProducts,
            ),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: _ActionTile(
              icon: Icons.category_rounded,
              title: 'Categories'.tr,
              subtitle: 'Organise your store'.tr,
              onTap: onCategories,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Ink(
          padding: EdgeInsets.all(14.w),
          decoration: DashboardCardDecoration.of(context, radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: primaryOrange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(icon, color: primaryOrange, size: 20.sp),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(Icons.arrow_forward_rounded, size: 14.sp, color: primaryOrange),
                  ),
                ],
              ),
              UIHelper.verticalSpace(12.h),
              Text(
                title,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
              ),
              UIHelper.verticalSpace(2.h),
              Text(
                subtitle,
                maxLines: 2,
                style: TextStyle(fontSize: 11.5.sp, height: 1.3, color: AppColorsTheme.textMutedColor(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
