import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/segmented_pill_tabs.dart';
import '../../controllers/website_coupons_controller.dart';

/// The Active Coupons / Expired switch above the coupons list.
class WebsiteCouponsTabBar extends StatelessWidget {
  final CouponTab selected;
  final ValueChanged<CouponTab> onSelected;

  const WebsiteCouponsTabBar({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SegmentedPillTabs(
      tabs: [
        for (final tab in CouponTab.values)
          switch (tab) {
            CouponTab.active =>
              SegmentedPillTab(label: 'Active Coupons'.tr, icon: Icons.confirmation_number_outlined),
            CouponTab.expired => SegmentedPillTab(label: 'Expired'.tr, icon: Icons.timer_off_outlined),
          },
      ],
      selectedIndex: selected.index,
      onSelected: (index) => onSelected(CouponTab.values[index]),
    );
  }
}
