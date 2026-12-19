import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// The latest wallet statement lines (money in green, money out red), or
/// an empty state before the first movement.
class SupplierRecentActivityCard extends StatelessWidget {
  final List<SupplierLedgerEntry> entries;

  /// Rows shown at most.
  final int limit;

  const SupplierRecentActivityCard({
    super.key,
    required this.entries,
    this.limit = 5,
  });

  @override
  Widget build(BuildContext context) {
    final rows = entries.take(limit).toList();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: rows.isEmpty ? 22.h : 4.h,
      ),
      decoration: DashboardCardDecoration.of(context),
      child: rows.isEmpty
          ? const _EmptyActivity()
          : Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColorsTheme.borderColor(context),
                    ),
                  _ActivityRow(entry: rows[i]),
                ],
              ],
            ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final SupplierLedgerEntry entry;

  const _ActivityRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = entry.isCredit ? successGreen : errorRed;
    final amount = entry.amount?.display ?? '';
    final details = [
      if (entry.createdAt != null)
        DateFormat('MMM d, yyyy').format(entry.createdAt!.toLocal()),
      if (entry.reference.isNotEmpty) entry.reference,
    ].join(' · ');

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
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
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded,
              color: color,
              size: 18.sp,
            ),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (details.isNotEmpty) ...[
                  UIHelper.verticalSpace(2.h),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (amount.isNotEmpty) ...[
            UIHelper.horizontalSpace(8.w),
            Text(
              '${entry.isCredit ? '+' : '−'}${amount.replaceFirst(RegExp(r'^[-−]'), '')}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: primaryOrange.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: primaryOrange,
            size: 26.sp,
          ),
        ),
        UIHelper.verticalSpace(10.h),
        Text(
          'supplier_no_activity'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w800,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
        UIHelper.verticalSpace(4.h),
        Text(
          'supplier_no_activity_msg'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            height: 1.4,
            color: AppColorsTheme.textMutedColor(context),
          ),
        ),
      ],
    );
  }
}
