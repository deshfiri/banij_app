import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';
import 'order_ui.dart';

/// Who ordered (with call and copy), where it goes, the billing address
/// when it differs, and the customer's note.
class OrderCustomerCard extends StatelessWidget {
  final WebsiteOrderDetail order;
  final ValueChanged<String> onCall;
  final void Function(String text, String what) onCopy;

  const OrderCustomerCard({super.key, required this.order, required this.onCall, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final c = order.customer;
    final main = AppColorsTheme.textMainColor(context);
    final border = AppColorsTheme.borderColor(context);
    final name = c.name ?? 'Guest customer'.tr;
    final billing = order.billingAddress;
    final shipping = order.shippingAddress;
    final showBilling = billing != null && billing.text != shipping?.text;

    return PartnerSectionCard(
      accentColor: AccentStripCard.accentAt(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21.r,
                backgroundColor: primaryOrange.withValues(alpha: 0.12),
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w900, color: main),
                    ),
                    UIHelper.verticalSpace(3.h),
                    OrderToneChip(
                      label: (c.isGuest ? 'Guest checkout' : 'Registered customer').tr,
                      tone: c.isGuest ? 'neutral' : 'info',
                      dense: true,
                    ),
                  ],
                ),
              ),
              if (c.mobile != null)
                _RoundAction(icon: Icons.call_rounded, tooltip: 'Call customer'.tr, onTap: () => onCall(c.mobile!)),
            ],
          ),
          if (c.mobile != null || c.email != null) ...[
            UIHelper.verticalSpace(12.h),
            Container(
              decoration: BoxDecoration(
                color: AppColorsTheme.innerCardBg(context),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  if (c.mobile != null)
                    _ContactRow(icon: Icons.phone_iphone_rounded, text: c.mobile!, onCopy: () => onCopy(c.mobile!, 'Mobile number'.tr)),
                  if (c.mobile != null && c.email != null) Divider(height: 1, color: border),
                  if (c.email != null)
                    _ContactRow(icon: Icons.mail_outline_rounded, text: c.email!, onCopy: () => onCopy(c.email!, 'Email'.tr)),
                ],
              ),
            ),
          ],
          if (shipping != null) ...[
            UIHelper.verticalSpace(14.h),
            _AddressBlock(
              title: 'Shipping address'.tr,
              icon: Icons.local_shipping_outlined,
              address: shipping,
              onCopy: () => onCopy([?shipping.name, ?shipping.phone, shipping.text].join('\n'), 'Address'.tr),
            ),
          ],
          if (showBilling) ...[
            UIHelper.verticalSpace(12.h),
            _AddressBlock(
              title: 'Billing address'.tr,
              icon: Icons.receipt_outlined,
              address: billing,
              onCopy: () => onCopy([?billing.name, ?billing.phone, billing.text].join('\n'), 'Address'.tr),
            ),
          ],
          if (order.customerNote != null) ...[
            UIHelper.verticalSpace(12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: warningYellow.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: warningYellow.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.sticky_note_2_outlined, size: 16.sp, color: warningYellow),
                  UIHelper.horizontalSpace(8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Customer note'.tr, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800, color: warningYellow)),
                        UIHelper.verticalSpace(2.h),
                        Text(order.customerNote!, style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: main)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundAction({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: successGreen.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      child: IconButton(tooltip: tooltip, onPressed: onTap, icon: Icon(icon, size: 19.sp, color: successGreen)),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onCopy;

  const _ContactRow({required this.icon, required this.text, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.only(left: 12.w),
      child: Row(
        children: [
          Icon(icon, size: 16.sp, color: muted),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: SelectableText(
              text,
              maxLines: 1,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context)),
            ),
          ),
          IconButton(
            tooltip: 'Copy'.tr,
            onPressed: onCopy,
            icon: Icon(Icons.copy_rounded, size: 16.sp, color: primaryOrange),
          ),
        ],
      ),
    );
  }
}

class _AddressBlock extends StatelessWidget {
  final String title;
  final IconData icon;
  final OrderAddress address;
  final VoidCallback onCopy;

  const _AddressBlock({required this.title, required this.icon, required this.address, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(color: infoBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
          child: Icon(icon, size: 17.sp, color: infoBlue),
        ),
        UIHelper.horizontalSpace(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: muted)),
              UIHelper.verticalSpace(3.h),
              if (address.name != null || address.phone != null)
                Text(
                  [?address.name, ?address.phone].join(' · '),
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: main),
                ),
              if (address.lines.isNotEmpty)
                Text(address.text, style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: main)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy'.tr,
          onPressed: onCopy,
          icon: Icon(Icons.copy_rounded, size: 16.sp, color: primaryOrange),
        ),
      ],
    );
  }
}
