import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Three primary shortcuts: Operations, Wallet and Application.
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
    final items = [
      (
        Icons.dashboard_customize_outlined,
        'supplier_qa_operations'.tr,
        onOperations,
      ),
      (
        Icons.account_balance_wallet_outlined,
        'supplier_qa_wallet'.tr,
        onWallet,
      ),
      (Icons.badge_outlined, 'supplier_qa_application'.tr, onApplication),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 6.w),
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, label, onTap) in items)
            Expanded(
              child: _Action(icon: icon, label: label, onTap: onTap),
            ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Action({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
        child: Column(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                color: primaryOrange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Icon(icon, color: primaryOrange, size: 22.sp),
            ),
            UIHelper.verticalSpace(7.h),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5.sp,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
