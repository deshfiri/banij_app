import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/coupon_provider.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../../website/presentation/new_coupon_screen.dart';
import '../../../../website/presentation/website_coupons_screen.dart';
import 'coupon_poster.dart';

/// The partner's running coupons as an auto-sliding carousel poster:
/// Automatically slides every 4 seconds when there are multiple active coupons (2+),
/// displaying animated dot indicators below the poster card.
class DashboardCouponPoster extends StatefulWidget {
  const DashboardCouponPoster({super.key});

  @override
  State<DashboardCouponPoster> createState() => _DashboardCouponPosterState();
}

class _DashboardCouponPosterState extends State<DashboardCouponPoster> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _autoSlideTimer;
  int _lastCouponCount = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  void _startAutoSlide(int count) {
    _autoSlideTimer?.cancel();
    if (count <= 1) return;
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextPage = (_currentPage + 1) % count;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CouponProvider>();
    final coupons = provider.active;
    if (coupons.isEmpty) {
      _autoSlideTimer?.cancel();
      return const SizedBox.shrink();
    }

    if (coupons.length != _lastCouponCount) {
      _lastCouponCount = coupons.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startAutoSlide(coupons.length);
      });
    }

    final clock = provider.clock;

    if (coupons.length == 1) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardSectionHeader(
              title: 'Coupons'.tr,
              actionLabel: 'See All'.tr,
              onAction: () => WebsiteCouponsScreen.open(context),
            ),
            UIHelper.verticalSpace(5.h),
            CouponPoster(
              coupon: coupons.first,
              clock: clock,
              onEdit: () => NewCouponScreen.open(context, coupon: coupons.first),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(
            title: 'Coupons'.tr,
            actionLabel: 'See All'.tr,
            onAction: () => WebsiteCouponsScreen.open(context),
          ),
          UIHelper.verticalSpace(5.h),
          AspectRatio(
            aspectRatio: 336 / 170,
            child: PageView.builder(
              controller: _pageController,
              itemCount: coupons.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) {
                final item = coupons[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: CouponPoster(
                    coupon: item,
                    clock: clock,
                    onEdit: () => NewCouponScreen.open(context, coupon: item),
                  ),
                );
              },
            ),
          ),
          UIHelper.verticalSpace(8.h),
          // Animated Dot Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              coupons.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: _currentPage == index ? 16.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: _currentPage == index ? primaryOrange : primaryOrange.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

