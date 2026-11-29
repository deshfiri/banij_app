import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// Three equal tiles with the supplier's offer, listing and fulfilment
/// totals ("—" when a total could not be loaded).
class SupplierOverviewStats extends StatelessWidget {
  final SupplierActivityCounts counts;

  const SupplierOverviewStats({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              icon: Icons.local_offer_outlined,
              color: primaryOrange,
              value: counts.offers,
              label: 'supplier_offers'.tr,
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: _StatTile(
              icon: Icons.inventory_2_outlined,
              color: infoBlue,
              value: counts.listings,
              label: 'supplier_listings'.tr,
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: _StatTile(
              icon: Icons.local_shipping_outlined,
              color: successGreen,
              value: counts.fulfilment,
              label: 'supplier_fulfilment'.tr,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int? value;
  final String label;

  const _StatTile({required this.icon, required this.color, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: color, size: 18.sp),
          ),
          UIHelper.verticalSpace(10.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value?.toString() ?? '—',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          UIHelper.verticalSpace(2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w600,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
