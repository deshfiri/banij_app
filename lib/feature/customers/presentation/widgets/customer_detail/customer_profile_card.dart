import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../partner_website/presentation/widgets/partner_ui.dart';
import '../../../../partner_website/presentation/widgets/website_orders/order_ui.dart';
import '../../../model/customer_models.dart';
import '../customer_ui.dart';

/// Who the customer is: initials, name, where they bought and whether they
/// have an account; their phone, email and address ("Not provided" when the
/// store kept none); and the store and date they registered.
class CustomerProfileCard extends StatelessWidget {
  final CustomerSummary customer;
  final String? address;

  const CustomerProfileCard({super.key, required this.customer, this.address});

  @override
  Widget build(BuildContext context) {
    final border = AppColorsTheme.borderColor(context);
    final address = this.address;

    return PartnerSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CustomerAvatar(customer: customer, radius: 28),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CustomerUi.name(customer),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(6.h),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [
                        CustomerSourceChip(customer: customer),
                        OrderToneChip(
                          label: (customer.isGuest ? 'Guest checkout' : 'Registered customer').tr,
                          tone: customer.isGuest ? 'neutral' : 'success',
                          dense: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          Container(
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                _ContactLine(icon: Icons.phone_iphone_rounded, label: 'Mobile number'.tr, value: customer.phone),
                Divider(height: 1, color: border),
                _ContactLine(icon: Icons.mail_outline_rounded, label: 'Email'.tr, value: customer.email),
                if (address != null) ...[
                  Divider(height: 1, color: border),
                  _ContactLine(icon: Icons.location_on_outlined, label: 'Address'.tr, value: address),
                ],
              ],
            ),
          ),
          UIHelper.verticalSpace(14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PartnerLabelValue(
                  label: 'customer_store'.tr,
                  value: customer.store.isEmpty ? '—' : customer.store,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: PartnerLabelValue(
                  label: 'customer_registered_on'.tr,
                  value: customer.isGuest ? 'customer_no_account'.tr : PartnerUi.date(customer.registeredAt),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Icon, label and value (selectable, so it can be copied); "Not provided"
/// in muted text when [value] is null.
class _ContactLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  const _ContactLine({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final value = this.value;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        children: [
          Icon(icon, size: 17.sp, color: muted),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11.sp, color: muted)),
                UIHelper.verticalSpace(2.h),
                if (value == null)
                  Text(
                    'customer_not_provided'.tr,
                    style: TextStyle(fontSize: 13.sp, fontStyle: FontStyle.italic, color: muted),
                  )
                else
                  SelectableText(
                    value,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
