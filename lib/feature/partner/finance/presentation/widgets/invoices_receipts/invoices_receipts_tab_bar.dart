import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/segmented_pill_tabs.dart';

/// The Invoices / Payment Receipts switch. The pill follows [controller], so
/// it also moves while the user swipes between the two lists.
class InvoicesReceiptsTabBar extends StatelessWidget {
  final TabController controller;

  const InvoicesReceiptsTabBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final animation = controller.animation!;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => SegmentedPillTabs(
        tabs: [
          SegmentedPillTab(label: 'Invoices'.tr, icon: Icons.receipt_long_outlined),
          SegmentedPillTab(label: 'Payment Receipts'.tr, icon: Icons.payments_outlined),
        ],
        selectedIndex: animation.value.round(),
        position: animation.value,
        onSelected: controller.animateTo,
      ),
    );
  }
}
