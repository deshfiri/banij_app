import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/model/supplier_dashboard_model.dart';

/// The wallet's payable totals: pending, eligible and settled side by side.
class SupplierPayablesCard extends StatelessWidget {
  final SupplierWalletModel wallet;

  const SupplierPayablesCard({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final payables = wallet.payables;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: primaryOrange.withValues(alpha: 0.20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PayableMetric(
              label: 'supplier_payable_pending'.tr,
              value: (payables.pending ?? SupplierMoney.zero).display,
              color: warningYellow,
            ),
          ),
          Expanded(
            child: _PayableMetric(
              label: 'supplier_payable_eligible'.tr,
              value: (payables.eligible ?? SupplierMoney.zero).display,
              color: primaryOrange,
            ),
          ),
          Expanded(
            child: _PayableMetric(
              label: 'supplier_payable_settled'.tr,
              value: (payables.settled ?? SupplierMoney.zero).display,
              color: successGreen,
            ),
          ),
        ],
      ),
    );
  }
}

/// One stage's total with its colour dot.
class _PayableMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _PayableMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            UIHelper.horizontalSpace(5.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(5.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}
