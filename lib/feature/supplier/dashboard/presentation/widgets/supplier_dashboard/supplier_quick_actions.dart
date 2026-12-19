import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';

/// The supplier's Quick Access row: Operations, Wallet, Application and
/// My Store, as the partner home's [QuickAccessTile]s in the same card.
class SupplierQuickActions extends StatelessWidget {
  final VoidCallback onOperations;
  final VoidCallback onWallet;
  final VoidCallback onApplication;

  const SupplierQuickActions({
    super.key,
    required this.onOperations,
    required this.onWallet,
    required this.onApplication,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = [
      QuickAccessTile(
        title: 'supplier_qa_operations'.tr,
        icon: Icons.dashboard_customize_outlined,
        onTap: onOperations,
      ),
      QuickAccessTile(
        title: 'supplier_qa_wallet'.tr,
        icon: Icons.account_balance_wallet_outlined,
        onTap: onWallet,
      ),
      QuickAccessTile(
        title: 'supplier_qa_application'.tr,
        icon: Icons.verified_user_outlined,
        onTap: onApplication,
      ),
      QuickAccessTile(
        title: 'My Store'.tr,
        icon: Icons.storefront_outlined,
        onTap: onOperations,
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
      decoration: DashboardCardDecoration.of(context, radius: DashboardCardDecoration.homeRadius),
      child: Row(
        children: [
          for (final tile in tiles) Expanded(child: tile),
        ],
      ),
    );
  }
}
