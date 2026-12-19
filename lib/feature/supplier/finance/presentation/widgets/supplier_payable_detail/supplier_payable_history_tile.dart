import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_payable_model.dart';
import 'supplier_payable_date_format.dart';

/// One status change: from and to, the reason and when; the latest
/// ([isLast]) has an orange dot.
class SupplierPayableHistoryTile extends StatelessWidget {
  final SupplierPayableHistoryModel history;
  final bool isLast;

  const SupplierPayableHistoryTile({
    super.key,
    required this.history,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final transition = [
      history.previousStatus,
      history.newStatus,
    ].where((status) => status.isNotEmpty).join(' → ');

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 3.h),
            child: Icon(
              Icons.circle,
              size: 9.sp,
              color: isLast ? primaryOrange : infoBlue,
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transition.isEmpty ? '—' : transition,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (history.reason.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Text(
                    history.reason,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
                if (history.changedAt.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Text(
                    formatSupplierPayableDate(history.changedAt),
                    style: TextStyle(
                      fontSize: 9.5.sp,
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
