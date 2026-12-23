import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/empty_state_widget.dart';
import '../../controllers/website_coupons_controller.dart';

/// Shown in place of the list when [tab] has no coupons.
class WebsiteCouponsEmpty extends StatelessWidget {
  final CouponTab tab;

  const WebsiteCouponsEmpty({super.key, required this.tab});

  @override
  Widget build(BuildContext context) {
    final isActive = tab == CouponTab.active;
    return Padding(
      padding: EdgeInsets.only(top: 60.h),
      child: EmptyStateWidget(
        icon: isActive ? Icons.confirmation_number_outlined : Icons.timer_off_outlined,
        message: (isActive ? 'No active coupons' : 'No expired coupons').tr,
        subtitle: (isActive
                ? 'Tap + to create a discount code.'
                : 'Coupons move here once their end date passes.')
            .tr,
      ),
    );
  }
}
