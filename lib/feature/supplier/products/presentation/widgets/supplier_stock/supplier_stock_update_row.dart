import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_stock_model.dart';
import 'supplier_stock_status_badge.dart';

/// One recent stock update: the quantity sent, its status and the date.
class SupplierStockUpdateRow extends StatelessWidget {
  final SupplierStockUpdateModel update;

  const SupplierStockUpdateRow({super.key, required this.update});

  @override
  Widget build(BuildContext context) {
    final quantity = update.quantity;
    final status = update.statusLabel.isNotEmpty
        ? update.statusLabel
        : update.status.replaceAll('_', ' ');
    final date = DateTime.tryParse(update.createdAt);
    final dateText = date == null
        ? update.createdAt
        : DateFormat.yMd().format(date.toLocal());
    final color = switch (update.status.toLowerCase()) {
      'pending' => warningYellow,
      'approved' => successGreen,
      'rejected' || 'cancelled' => errorRed,
      _ => AppColorsTheme.textMutedColor(context),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 15.sp, color: color),
          UIHelper.horizontalSpace(7.w),
          if (quantity != null)
            Text(
              NumberFormat.decimalPattern().format(quantity),
              style: TextStyle(
                color: AppColorsTheme.textMainColor(context),
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          if (status.isNotEmpty) ...[
            UIHelper.horizontalSpace(7.w),
            SupplierStockStatusBadge(label: status, color: color),
          ],
          const Spacer(),
          if (dateText.isNotEmpty)
            Text(
              dateText,
              style: TextStyle(
                color: AppColorsTheme.textMutedColor(context),
                fontSize: 10.sp,
              ),
            ),
        ],
      ),
    );
  }
}
