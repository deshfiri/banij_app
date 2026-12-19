import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../partner_ui.dart';

/// No orders: "No orders yet", or when [filtered] "No orders match" with a
/// Clear filters button.
class WebsiteOrdersEmpty extends StatelessWidget {
  final bool filtered;
  final VoidCallback onClear;

  const WebsiteOrdersEmpty({super.key, required this.filtered, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(32.w, 60.h, 32.w, 24.h),
      child: Column(
        children: [
          Container(
            width: 76.w,
            height: 76.w,
            decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(
              filtered ? Icons.search_off_rounded : Icons.receipt_long_rounded,
              size: 34.sp,
              color: primaryOrange,
            ),
          ),
          UIHelper.verticalSpace(16.h),
          Text(
            (filtered ? 'No orders match' : 'No orders yet').tr,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          Text(
            (filtered
                    ? 'Try another order number or customer name, or clear the filters.'
                    : 'Orders customers place on your storefront appear here.')
                .tr,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: muted),
          ),
          if (filtered) ...[
            UIHelper.verticalSpace(14.h),
            PartnerActionButton(label: 'Clear filters'.tr, icon: Icons.filter_alt_off_rounded, onPressed: onClear),
          ],
        ],
      ),
    );
  }
}
