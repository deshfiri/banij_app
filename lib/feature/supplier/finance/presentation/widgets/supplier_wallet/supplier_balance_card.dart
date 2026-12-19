import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/model/supplier_dashboard_model.dart';

/// The wallet's hero card: the available balance, the total, available and
/// reserved amounts, and the button that calls [onRequestWithdrawal].
class SupplierBalanceCard extends StatelessWidget {
  final SupplierWalletModel wallet;

  /// Opens Withdrawals, where a withdrawal is requested.
  final VoidCallback onRequestWithdrawal;

  const SupplierBalanceCard({
    super.key,
    required this.wallet,
    required this.onRequestWithdrawal,
  });

  @override
  Widget build(BuildContext context) {
    final balances = wallet.balances;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.homeHeroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.22),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'supplier_available_balance'.tr,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          UIHelper.verticalSpace(4.h),
          Text(
            (balances?.available ?? SupplierMoney.zero).display,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          UIHelper.verticalSpace(16.h),
          Row(
            children: [
              Expanded(
                child: _BalanceMetric(
                  label: 'Total',
                  value: (balances?.total ?? SupplierMoney.zero).display,
                ),
              ),
              Expanded(
                child: _BalanceMetric(
                  label: 'Available',
                  value: (balances?.available ?? SupplierMoney.zero).display,
                ),
              ),
              Expanded(
                child: _BalanceMetric(
                  label: 'Reserved',
                  value: (balances?.reserved ?? SupplierMoney.zero).display,
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(16.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton.icon(
              onPressed: onRequestWithdrawal,
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: Text(
                'supplier_withdrawal_request'.tr,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: primaryOrange,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One amount under the balance, in white on the hero gradient.
class _BalanceMetric extends StatelessWidget {
  final String label;
  final String value;

  const _BalanceMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
        UIHelper.verticalSpace(2.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
