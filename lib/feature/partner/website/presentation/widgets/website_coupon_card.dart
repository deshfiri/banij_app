import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../model/website_coupon_model.dart';

/// Ticket-style coupon card widget matching the reference screenshot design:
/// Left thumbnail, middle product title & discount pill, vertical dashed divider,
/// right-side countdown timer box, total saved amount, edit button, and active toggle switch.
class WebsiteCouponCard extends StatefulWidget {
  final WebsiteCouponModel coupon;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggleActive;
  final Color accentColor;

  const WebsiteCouponCard({
    super.key,
    required this.coupon,
    required this.onEdit,
    required this.onToggleActive,
    this.accentColor = primaryOrange,
  });

  @override
  State<WebsiteCouponCard> createState() => _WebsiteCouponCardState();
}

class _WebsiteCouponCardState extends State<WebsiteCouponCard> {
  WebsiteCouponModel get _coupon => widget.coupon;
  Timer? _timer;
  late Duration _remaining = _coupon.expiresAt.difference(DateTime.now());

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final diff = _coupon.expiresAt.difference(DateTime.now());
      setState(() => _remaining = diff);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedCountdown {
    if (_remaining.isNegative) return 'Expired'.tr;
    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;
    return '${days.toString().padLeft(2, '0')}d : ${hours.toString().padLeft(2, '0')}h :\n${minutes.toString().padLeft(2, '0')}m : ${seconds.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.accentColor;

    return AccentStripCard(
      accentColor: accent,
      radius: DashboardCardDecoration.homeRadius,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Product Thumbnail
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  color: AppColorsTheme.innerCardBg(context),
                  border: Border.all(color: AppColorsTheme.borderColor(context)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: _coupon.imageAsset != null
                      ? Image.asset(_coupon.imageAsset!, fit: BoxFit.cover)
                      : Icon(Icons.confirmation_number_rounded, color: primaryOrange, size: 32.sp),
                ),
              ),
              UIHelper.horizontalSpace(12.w),

              // Middle: Discount Pill, Title, Validity Date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Discount Pill Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        _coupon.discountText,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                    ),
                    UIHelper.verticalSpace(6.h),
                    // Product Title
                    Text(
                      _coupon.productTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(6.h),
                    // Validity Date with Calendar Icon
                    Row(
                      children: [
                        Icon(Icons.calendar_month_rounded, size: 13.sp, color: primaryOrange),
                        UIHelper.horizontalSpace(4.w),
                        Expanded(
                          child: Text(
                            '${'Valid'.tr}: ${_coupon.validUntilText.replaceAll('Valid until ', '')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorsTheme.textMutedColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              UIHelper.horizontalSpace(8.w),
              // Vertical Dashed Divider
              const _VerticalDashedDivider(),
              UIHelper.horizontalSpace(8.w),

              // Right: Countdown Timer Box
              Container(
                width: 86.w,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: accent.withValues(alpha: 0.25)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer_outlined, size: 18.sp, color: accent),
                    UIHelper.verticalSpace(4.h),
                    Text(
                      _formattedCountdown,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9.5.sp,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(10.h),
          Divider(color: AppColorsTheme.borderColor(context), height: 1.h),
          UIHelper.verticalSpace(8.h),
          // Bottom Row: Total Saved, Edit Button, Active Toggle Switch
          Row(
            children: [
              Text(
                '${'Total saved'.tr}: ',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
              Flexible(
                child: Text(
                  _coupon.totalSaved,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(6.w),
              // Edit Button
              InkWell(
                onTap: widget.onEdit,
                borderRadius: BorderRadius.circular(6.r),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Edit'.tr,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      UIHelper.horizontalSpace(2.w),
                      Icon(Icons.arrow_forward_rounded, size: 11.sp, color: accent),
                    ],
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              // Active Toggle Switch
              SizedBox(
                height: 26.h,
                child: Switch(
                  value: _coupon.isActive,
                  activeTrackColor: primaryOrange.withValues(alpha: 0.3),
                  inactiveThumbColor: AppColorsTheme.textMutedColor(context),
                  inactiveTrackColor: isDark ? const Color(0xFF2C2E42) : const Color(0xFFE2E8F0),
                  onChanged: (val) {
                    setState(() => _coupon.isActive = val);
                    widget.onToggleActive(val);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vertical dashed rule separating coupon details from timer box.
class _VerticalDashedDivider extends StatelessWidget {
  const _VerticalDashedDivider();

  @override
  Widget build(BuildContext context) {
    const dash = 5.0;
    const gap = 4.0;
    return SizedBox(
      width: 1.w,
      height: 72.h,
      child: CustomPaint(
        painter: _DashedLinePainter(color: AppColorsTheme.borderColor(context), dash: dash, gap: gap),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double dash;
  final double gap;

  const _DashedLinePainter({required this.color, required this.dash, required this.gap});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    double startY = 0;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dash), paint);
      startY += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) => oldDelegate.color != color;
}
