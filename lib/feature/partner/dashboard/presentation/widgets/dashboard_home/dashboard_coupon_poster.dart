import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/coupon_provider.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../../website/model/website_coupon_model.dart';
import '../../../../website/presentation/new_coupon_screen.dart';
import '../../../../website/presentation/website_coupons_screen.dart';
import 'coupon_poster.dart';

/// The partner's running coupon as a poster that opens it for editing, with
/// See All for the whole list. Takes no space while no coupon is running.
class DashboardCouponPoster extends StatelessWidget {
  const DashboardCouponPoster({super.key});

  @override
  Widget build(BuildContext context) {
    final coupon = context.select<CouponProvider, WebsiteCouponModel?>((p) => p.featured);
    if (coupon == null) return const SizedBox.shrink();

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
            coupon: coupon,
            clock: context.read<CouponProvider>().clock,
            onEdit: () => NewCouponScreen.open(context, coupon: coupon),
          ),
        ],
      ),
    );
  }
}
