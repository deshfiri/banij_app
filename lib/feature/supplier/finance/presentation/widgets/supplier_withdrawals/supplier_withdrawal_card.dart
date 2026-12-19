import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_withdrawal_model.dart';

/// One withdrawal request: its reference, status, payout destination and
/// amount; the whole card calls [onTap] when given.
class SupplierWithdrawalCard extends StatelessWidget {
  final SupplierWithdrawalModel withdrawal;

  /// Opens the withdrawal's detail.
  final VoidCallback? onTap;

  const SupplierWithdrawalCard({
    super.key,
    required this.withdrawal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = withdrawal.statusLabel;
    final key = '${withdrawal.status}_${withdrawal.statusTone}_$status'
        .toLowerCase();
    final statusColor =
        key.contains('paid') ||
            key.contains('approved') ||
            key.contains('success')
        ? successGreen
        : key.contains('reject') ||
              key.contains('cancel') ||
              key.contains('failed')
        ? errorRed
        : warningYellow;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? darkCardBorderColor
              : primaryOrange.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 4.w, color: primaryOrange),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        withdrawal.reference.isEmpty
                            ? withdrawal.id
                            : withdrawal.reference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                UIHelper.verticalSpace(10.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${withdrawal.payoutLabel}${withdrawal.payoutMaskedNumber.isEmpty ? '' : ' (${withdrawal.payoutMaskedNumber})'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ),
                    Text(
                      withdrawal.amount?.formatted ?? '৳0.00',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: primaryOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Whole card opens the withdrawal; on top so the ripple shows.
          if (onTap != null)
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap),
              ),
            ),
        ],
      ),
    );
  }
}
