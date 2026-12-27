import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/website_coupon_model.dart';
import 'coupon_countdown.dart';
import 'coupon_offer_stub.dart';

/// One coupon as a compact ticket: the offer and code on its stub, then the
/// product and minimum order, the time left and usage, and the total saved
/// with Edit, Delete and the on/off switch.
class WebsiteCouponCard extends StatelessWidget {
  static const double _radius = 16;

  final WebsiteCouponModel coupon;

  /// The current time, for the countdown.
  final ValueListenable<DateTime> clock;
  final bool isExpired;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<bool> onActiveChanged;

  /// Colour of the strip down the card's left side while the coupon runs.
  final Color accentColor;

  const WebsiteCouponCard({
    super.key,
    required this.coupon,
    required this.clock,
    required this.isExpired,
    required this.onEdit,
    this.onDelete,
    required this.onActiveChanged,
    this.accentColor = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    final isRunning = coupon.isActive && !isExpired;

    return AccentStripCard(
      accentColor: isRunning ? accentColor : AccentStripCard.neutralOf(context),
      radius: _radius,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // One less than the card's radius: it sits inside the border.
            CouponOfferStub(coupon: coupon, isRunning: isRunning, radius: _radius - 1),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 6.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CouponProduct(coupon: coupon, isRunning: isRunning),
                    UIHelper.verticalSpace(8.h),
                    _CouponUsage(coupon: coupon, clock: clock, isExpired: isExpired, isRunning: isRunning),
                    UIHelper.verticalSpace(4.h),
                    _CouponActions(
                      coupon: coupon,
                      isExpired: isExpired,
                      onEdit: onEdit,
                      onDelete: onDelete,
                      onActiveChanged: onActiveChanged,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Product image beside its title and the minimum order.
class _CouponProduct extends StatelessWidget {
  final WebsiteCouponModel coupon;
  final bool isRunning;

  const _CouponProduct({required this.coupon, required this.isRunning});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);

    return Row(
      children: [
        _CouponImage(asset: coupon.imageAsset),
        UIHelper.horizontalSpace(8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                coupon.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: isRunning ? AppColorsTheme.textMainColor(context) : muted,
                ),
              ),
              UIHelper.verticalSpace(1.h),
              Text(
                coupon.minOrderText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5.sp, height: 1.25, fontWeight: FontWeight.w500, color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Product image, or a coupon icon when there is none or it fails to load.
class _CouponImage extends StatelessWidget {
  final String? asset;

  const _CouponImage({this.asset});

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(Icons.confirmation_number_rounded, color: primaryOrange, size: 18.sp);

    return Container(
      width: 38.w,
      height: 38.w,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: primaryOrange.withValues(alpha: 0.18)),
      ),
      child: asset == null
          ? placeholder
          : (asset!.startsWith('http')
              ? Image.network(asset!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder)
              : Image.asset(asset!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder)),
    );
  }
}

/// Time left and "42/100 used" over a thin progress bar, or just "42 used"
/// when the coupon has no limit.
class _CouponUsage extends StatelessWidget {
  final WebsiteCouponModel coupon;
  final ValueListenable<DateTime> clock;
  final bool isExpired;
  final bool isRunning;

  const _CouponUsage({
    required this.coupon,
    required this.clock,
    required this.isExpired,
    required this.isRunning,
  });

  @override
  Widget build(BuildContext context) {
    final color = isRunning ? primaryOrange : AccentStripCard.neutralOf(context);
    final limit = coupon.totalLimit;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: CouponCountdown(startsAt: coupon.startsAt, expiresAt: coupon.expiresAt, clock: clock)),
            UIHelper.horizontalSpace(6.w),
            Text(
              (limit == null ? '@used used' : '@used/@total used')
                  .trParams({'used': '${coupon.usedCount}', 'total': '$limit'}),
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
          ],
        ),
        if (limit != null) ...[
          UIHelper.verticalSpace(6.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: coupon.usagePercentage,
              minHeight: 4.h,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ],
      ],
    );
  }
}

/// Total saved, Edit, Delete, and the on/off switch (none once expired).
class _CouponActions extends StatelessWidget {
  final WebsiteCouponModel coupon;
  final bool isExpired;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<bool> onActiveChanged;

  const _CouponActions({
    required this.coupon,
    required this.isExpired,
    required this.onEdit,
    this.onDelete,
    required this.onActiveChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total saved'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 9.5.sp, color: AppColorsTheme.textMutedColor(context)),
              ),
              Text(
                coupon.totalSavedText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_outlined, size: 14.sp, color: primaryOrange),
                UIHelper.horizontalSpace(3.w),
                Text(
                  'Edit'.tr,
                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: primaryOrange),
                ),
              ],
            ),
          ),
        ),
        if (onDelete != null) ...[
          UIHelper.horizontalSpace(2.w),
          InkWell(
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => Dialog(
                  backgroundColor: AppColorsTheme.cardBg(ctx),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delete Coupon'.tr,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(ctx),
                          ),
                        ),
                        UIHelper.verticalSpace(12.h),
                        Text(
                          'Are you sure you want to delete this coupon?'.tr,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            height: 1.4,
                            color: AppColorsTheme.textMutedColor(ctx),
                          ),
                        ),
                        UIHelper.verticalSpace(20.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                              ),
                              child: Text(
                                'Cancel'.tr,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorsTheme.textMutedColor(ctx),
                                ),
                              ),
                            ),
                            UIHelper.horizontalSpace(12.w),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: errorRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              child: Text(
                                'Delete'.tr,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
              if (confirm == true) onDelete!();
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
              child: Icon(Icons.delete_outline_rounded, size: 16.sp, color: errorRed),
            ),
          ),
        ],
        if (!isExpired) ...[
          UIHelper.horizontalSpace(2.w),
          Tooltip(
            message: (coupon.isActive ? 'Active' : 'Paused').tr,
            child: SizedBox(
              height: 34.h,
              child: FittedBox(
                child: Switch.adaptive(
                  value: coupon.isActive,
                  activeTrackColor: primaryOrange,
                  onChanged: onActiveChanged,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
