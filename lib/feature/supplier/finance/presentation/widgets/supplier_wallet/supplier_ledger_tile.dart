import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/model/supplier_dashboard_model.dart';

/// One statement entry: a credit (green, down arrow) or debit (red, up
/// arrow) with its title, description and amount.
class SupplierLedgerTile extends StatelessWidget {
  final SupplierLedgerEntry entry;

  const SupplierLedgerTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = entry.isCredit ? successGreen : errorRed;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              entry.isCredit
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: color,
              size: 18.sp,
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (entry.description.isNotEmpty)
                  Text(
                    entry.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Text(
            entry.amount?.display ?? '৳0.00',
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
