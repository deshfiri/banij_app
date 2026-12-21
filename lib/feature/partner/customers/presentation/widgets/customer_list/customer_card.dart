import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../website/presentation/widgets/website_orders/order_ui.dart';
import '../../../model/customer_models.dart';
import '../customer_ui.dart';

/// One customer in the list (see [AccentStripCard]): initials, name and
/// store, where they bought, how to reach them (and "Guest" without an
/// account), then their orders, total spent (as the server formats it) and
/// last order.
class CustomerCard extends StatelessWidget {
  final CustomerSummary customer;
  final VoidCallback onTap;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const CustomerCard({
    super.key,
    required this.customer,
    required this.onTap,
    this.accentColor = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    final phone = customer.phone;
    final email = customer.email;

    return AccentStripCard(
      accentColor: accentColor,
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomerAvatar(customer: customer),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CustomerUi.name(customer),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(3.h),
                    OrderFact(
                      icon: Icons.store_mall_directory_outlined,
                      text: customer.store.isEmpty ? '—' : customer.store,
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 130.w),
                child: CustomerSourceChip(customer: customer),
              ),
            ],
          ),
          UIHelper.verticalSpace(10.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 6.h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (phone != null) OrderFact(icon: Icons.phone_iphone_rounded, text: phone),
              if (email != null) OrderFact(icon: Icons.mail_outline_rounded, text: email),
              if (phone == null && email == null)
                OrderFact(icon: Icons.contact_phone_outlined, text: 'customers_no_contact'.tr),
              if (customer.isGuest)
                OrderToneChip(label: 'customers_guest'.tr, tone: 'neutral', dense: true),
            ],
          ),
          Divider(height: 20.h, color: AppColorsTheme.borderColor(context)),
          Row(
            children: [
              Expanded(child: CustomerStats(customer: customer)),
              Icon(Icons.chevron_right_rounded, size: 20.sp, color: AppColorsTheme.textMutedColor(context)),
            ],
          ),
        ],
      ),
    );
  }
}
