import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_withdrawal_model.dart';

/// One saved payout method: its icon (bank or wallet), name, type and
/// masked number, outlined and marked when it is the default.
class SupplierPayoutMethodTile extends StatelessWidget {
  final SupplierPayoutMethodModel method;

  const SupplierPayoutMethodTile({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    final title = method.label.isNotEmpty
        ? method.label
        : method.typeLabel.isNotEmpty
        ? method.typeLabel
        : 'Payout method'.tr;
    final details = [
      if (method.typeLabel.isNotEmpty && method.typeLabel != title)
        method.typeLabel,
      if (method.maskedNumber.isNotEmpty) method.maskedNumber,
    ].join('  •  ');
    final icon = method.typeLabel.toLowerCase().contains('bank')
        ? Icons.account_balance_rounded
        : Icons.account_balance_wallet_rounded;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: method.isDefault
              ? primaryOrange
              : AppColorsTheme.borderColor(context),
          width: method.isDefault ? 1.2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24.sp, color: primaryOrange),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8.w,
                  runSpacing: 4.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    if (method.isDefault) const _SupplierDefaultBadge(),
                  ],
                ),
                if (details.isNotEmpty) ...[
                  UIHelper.verticalSpace(4.h),
                  Text(
                    details,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The "Default" mark next to the default method's name.
class _SupplierDefaultBadge extends StatelessWidget {
  const _SupplierDefaultBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        'Default'.tr,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: primaryOrange,
        ),
      ),
    );
  }
}
