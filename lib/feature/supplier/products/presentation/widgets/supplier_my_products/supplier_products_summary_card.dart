import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';

/// The orange card above My products: how many products, how many are
/// preferred and how many units are available ("—" while [isLoading]).
class SupplierProductsSummaryCard extends StatelessWidget {
  final int productCount;
  final int preferredCount;
  final int availableUnits;
  final bool isLoading;

  const SupplierProductsSummaryCard({
    super.key,
    required this.productCount,
    required this.preferredCount,
    required this.availableUnits,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.homeHeroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.15),
            blurRadius: 12.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _ProductSummaryMetric(
              label: 'supplier_my_products_count'.tr,
              value: isLoading ? '—' : '$productCount',
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _ProductSummaryMetric(
              label: 'supplier_my_products_preferred'.tr,
              value: isLoading ? '—' : '$preferredCount',
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _ProductSummaryMetric(
              label: 'supplier_stock_available'.tr,
              value: isLoading ? '—' : '$availableUnits',
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() => Container(
    width: 1,
    height: 34.h,
    margin: EdgeInsets.symmetric(horizontal: 8.w),
    color: Colors.white.withValues(alpha: 0.28),
  );
}

/// One figure in the summary card: the value above its label.
class _ProductSummaryMetric extends StatelessWidget {
  final String label;
  final String value;

  const _ProductSummaryMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9.5.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
      ],
    );
  }
}
