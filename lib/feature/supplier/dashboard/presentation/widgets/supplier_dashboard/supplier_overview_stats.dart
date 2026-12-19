import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';

/// The supplier's three headline figures in one card: active listings,
/// approved offers and units in stock, side by side ("—" when a figure
/// could not be loaded). Below them, what needs attention (listings in
/// review, stock updates and withdrawals awaiting review) or, before
/// approval, why the figures are still empty.
class SupplierOverviewStats extends StatelessWidget {
  final SupplierActivityCounts counts;

  /// Approved and not suspended: listings, offers and stock are open.
  final bool isOperational;

  const SupplierOverviewStats({
    super.key,
    required this.counts,
    this.isOperational = true,
  });

  @override
  Widget build(BuildContext context) {
    final inReview = counts.listingsInReview ?? 0;
    final stock = counts.stock;
    final pendingStock = stock?.pendingUpdates ?? 0;
    final pendingWithdrawals = counts.withdrawalsPending ?? 0;
    final border = AppColorsTheme.borderColor(context);

    final attention = <String>[
      if (inReview > 0)
        'supplier_listings_in_review'.trParams({'count': '$inReview'}),
      if (pendingStock > 0)
        'supplier_stock_pending'.trParams({'count': '$pendingStock'}),
      if (pendingWithdrawals > 0)
        'supplier_withdrawals_pending_count'.trParams({
          'count': '$pendingWithdrawals',
        }),
    ];

    return Container(
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _Figure(
                      icon: Icons.assignment_outlined,
                      color: primaryOrange,
                      value: counts.activeListings,
                      label: 'supplier_active_listings'.tr,
                      dimmed: !isOperational,
                    ),
                  ),
                  VerticalDivider(width: 1, thickness: 1, color: border),
                  Expanded(
                    child: _Figure(
                      icon: Icons.local_offer_outlined,
                      color: primaryOrange,
                      value: counts.offers,
                      label: 'supplier_approved_offers'.tr,
                      dimmed: !isOperational,
                    ),
                  ),
                  VerticalDivider(width: 1, thickness: 1, color: border),
                  Expanded(
                    child: _Figure(
                      icon: Icons.inventory_2_outlined,
                      color: primaryOrange,
                      value: counts.stockUnits,
                      label: 'supplier_stock_available'.tr,
                      dimmed: !isOperational,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isOperational)
            _Footer(
              icon: Icons.lock_outline_rounded,
              color: AppColorsTheme.textMutedColor(context),
              lines: ['supplier_overview_locked'.tr],
            )
          else if (attention.isNotEmpty)
            _Footer(
              icon: Icons.notifications_active_outlined,
              color: ToneBadge.styleFor('warning').$1,
              lines: attention,
            )
          else if (stock != null && stock.offers > 0)
            _Footer(
              icon: Icons.check_circle_outline_rounded,
              color: successGreen,
              lines: [
                'supplier_stock_hint'.trParams({'count': '${stock.offers}'}),
              ],
            ),
        ],
      ),
    );
  }
}

/// Icon, figure and label, centred in a column.
class _Figure extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int? value;
  final String label;
  final bool dimmed;

  const _Figure({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: dimmed ? 0.07 : 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              icon,
              color: dimmed ? color.withValues(alpha: 0.5) : color,
              size: 19.sp,
            ),
          ),
          UIHelper.verticalSpace(8.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value == null ? '—' : NumberFormat.decimalPattern().format(value),
              style: TextStyle(
                fontSize: 21.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
                color: dimmed ? main.withValues(alpha: 0.45) : main,
              ),
            ),
          ),
          UIHelper.verticalSpace(2.h),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tinted strip at the bottom of the card with one line per item.
class _Footer extends StatelessWidget {
  final IconData icon;
  final Color color;
  final List<String> lines;

  const _Footer({required this.icon, required this.color, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border(
          top: BorderSide(color: AppColorsTheme.borderColor(context)),
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 4.h),
              child: Row(
                children: [
                  Icon(icon, size: 14.sp, color: color),
                  UIHelper.horizontalSpace(6.w),
                  Expanded(
                    child: Text(
                      lines[i],
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
