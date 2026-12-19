import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/tab_hero_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../shared/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';
import '../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import 'widgets/supplier_operations/supplier_operation_items.dart';
import 'widgets/supplier_operations/supplier_operations_menu.dart';

/// Supplier Operations tab (bottom-nav index 3): the shared tab hero and
/// the supplier portal's operations (listings, batches, products, stock,
/// allocated orders, fulfilment, addresses).
class SupplierOperationsScreenBody extends StatelessWidget {
  final VoidCallback? onOpenDrawer;
  final VoidCallback onProfileTap;

  const SupplierOperationsScreenBody({
    super.key,
    this.onOpenDrawer,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColorsTheme.pageBackground(context),
      child: Column(
        children: [
          TabHeroHeader(
            title: 'operations'.tr,
            subtitle: 'operations_subtitle'.tr,
            icon: Icons.local_shipping_rounded,
            trailing: HeroCountPill(label: 'supplier_operations_pill'.tr),
            onOpenDrawer: onOpenDrawer,
            onProfile: onProfileTap,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h + CustomBottomNavBar.contentClearance(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardSectionHeader(title: 'supplier_operations_tools'.tr),
                  UIHelper.verticalSpace(12.h),
                  const SupplierOperationsMenu(
                    items: SupplierOperationItem.all,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
