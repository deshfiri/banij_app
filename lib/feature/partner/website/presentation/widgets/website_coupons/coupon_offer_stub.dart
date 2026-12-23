import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_coupon_model.dart';

/// The ticket's offer: the discount in large type over the coupon code, on
/// an orange panel with a perforated right edge. Grey when the coupon is
/// not [isRunning].
class CouponOfferStub extends StatelessWidget {
  final WebsiteCouponModel coupon;
  final bool isRunning;

  /// Corner radius on the left, to follow the card it sits in.
  final double radius;

  const CouponOfferStub({super.key, required this.coupon, required this.isRunning, required this.radius});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _PerforatedEdgeClipper(radius: radius.r, notch: 3.5.r),
      child: Container(
        width: 96.w,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isRunning ? const [heroHomeStart, heroHomeEnd] : const [Color(0xFF8B95A5), textMuted],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The page header's soft circles.
            Positioned(top: -26.w, right: -20.w, child: _circle(70.w)),
            Positioned(bottom: -30.w, left: -24.w, child: _circle(76.w)),
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 10.h, 12.w, 10.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _line(coupon.offerValue, size: 27, weight: FontWeight.w900),
                  _line(
                    'OFF'.tr,
                    size: 13,
                    weight: FontWeight.w800,
                    // Spacing would pull Bengali vowel signs off their letters.
                    spacing: Get.locale?.languageCode == 'bn' ? 0 : 3,
                  ),
                  UIHelper.verticalSpace(9.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6.r)),
                    child: _line(
                      coupon.code,
                      size: 10,
                      weight: FontWeight.w800,
                      spacing: 0.4,
                      color: isRunning ? heroHomeEnd : textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.10), shape: BoxShape.circle),
      );

  /// One line that shrinks to fit, so a long amount or code is never cut.
  Widget _line(
    String text, {
    required double size,
    required FontWeight weight,
    double spacing = 0,
    Color color = Colors.white,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(fontSize: size.sp, height: 1.15, fontWeight: weight, letterSpacing: spacing, color: color),
      ),
    );
  }
}

/// Rounds the left corners and bites half circles out of the right edge.
class _PerforatedEdgeClipper extends CustomClipper<Path> {
  final double radius;
  final double notch;

  const _PerforatedEdgeClipper({required this.radius, required this.notch});

  @override
  Path getClip(Size size) {
    final panel = Path()
      ..addRRect(RRect.fromRectAndCorners(
        Offset.zero & size,
        topLeft: Radius.circular(radius),
        bottomLeft: Radius.circular(radius),
      ));
    // Whole notches only, evenly spread over the height.
    final count = (size.height / (notch * 3)).floor();
    final step = size.height / count;
    final notches = Path();
    for (var i = 0; i < count; i++) {
      notches.addOval(Rect.fromCircle(center: Offset(size.width, step * (i + 0.5)), radius: notch));
    }
    return Path.combine(PathOperation.difference, panel, notches);
  }

  @override
  bool shouldReclip(_PerforatedEdgeClipper oldClipper) =>
      oldClipper.radius != radius || oldClipper.notch != notch;
}
