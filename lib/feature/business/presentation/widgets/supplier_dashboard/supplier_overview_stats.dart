import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// The supplier's three headline figures as compact cards: active listings
/// (with how many await review), approved offers and units in stock (with
/// pending availability updates). "—" when a figure could not be loaded.
class SupplierOverviewStats extends StatelessWidget {
  final SupplierActivityCounts counts;

  const SupplierOverviewStats({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    final inReview = counts.listingsInReview;
    final stock = counts.stock;

    return Column(
      children: [
        _MetricCard(
          icon: Icons.assignment_outlined,
          color: primaryOrange,
          title: 'supplier_active_listings'.tr,
          value: counts.activeListings,
          caption: inReview == null ? null : 'supplier_listings_in_review'.trParams({'count': '$inReview'}),
          captionNeedsAttention: (inReview ?? 0) > 0,
        ),
        UIHelper.verticalSpace(10.h),
        _MetricCard(
          icon: Icons.local_offer_outlined,
          color: infoBlue,
          title: 'supplier_approved_offers'.tr,
          value: counts.offers,
          caption: 'supplier_offers_hint'.tr,
        ),
        UIHelper.verticalSpace(10.h),
        _MetricCard(
          icon: Icons.inventory_2_outlined,
          color: successGreen,
          title: 'supplier_stock_available'.tr,
          value: stock?.units,
          caption: stock == null
              ? null
              : stock.pendingUpdates > 0
                  ? 'supplier_stock_pending'.trParams({'count': '${stock.pendingUpdates}'})
                  : 'supplier_stock_hint'.trParams({'count': '${stock.offers}'}),
          captionNeedsAttention: (stock?.pendingUpdates ?? 0) > 0,
        ),
      ],
    );
  }
}

/// Icon tile, title over a caption, and the figure on the right.
class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final int? value;
  final String? caption;

  /// Caption in the warning colour with a dot (something awaits review).
  final bool captionNeedsAttention;

  const _MetricCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    this.caption,
    this.captionNeedsAttention = false,
  });

  @override
  Widget build(BuildContext context) {
    final (attention, _) = ToneBadge.styleFor('warning');
    final caption = this.caption;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (caption != null && caption.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Row(
                    children: [
                      if (captionNeedsAttention) ...[
                        Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(color: attention, shape: BoxShape.circle),
                        ),
                        UIHelper.horizontalSpace(5.w),
                      ],
                      Flexible(
                        child: Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: captionNeedsAttention ? FontWeight.w700 : FontWeight.w500,
                            color: captionNeedsAttention ? attention : AppColorsTheme.textMutedColor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Text(
            value == null ? '—' : NumberFormat.decimalPattern().format(value),
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
