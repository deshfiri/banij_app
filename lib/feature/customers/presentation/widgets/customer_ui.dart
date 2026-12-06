import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../partner_website/presentation/widgets/partner_ui.dart';
import '../../../partner_website/presentation/widgets/website_orders/order_ui.dart';
import '../../model/customer_models.dart';

/// Labels and icons for partner customers.
abstract final class CustomerUi {
  /// The name, else the phone or email, else "Guest customer".
  static String name(CustomerSummary c) => c.displayName ?? 'Guest customer'.tr;

  /// Where they bought: the server's label, else ours.
  static String kindLabel(CustomerSummary c) => c.kindLabel.isNotEmpty
      ? c.kindLabel
      : (c.kind == CustomerSource.external ? 'customers_source_external' : 'customers_source_website').tr;

  static IconData sourceIcon(String kind) =>
      kind == CustomerSource.external ? Icons.storefront_rounded : Icons.language_rounded;

  static String audienceLabel(String audience) => switch (audience) {
        CustomerAudience.guests => 'customers_audience_guests'.tr,
        CustomerAudience.all => 'All'.tr,
        _ => 'Registered'.tr,
      };
}

/// Round avatar with the customer's initials (a person icon without a
/// name).
class CustomerAvatar extends StatelessWidget {
  final CustomerSummary customer;
  final double radius;

  const CustomerAvatar({super.key, required this.customer, this.radius = 21});

  @override
  Widget build(BuildContext context) {
    final initials = customer.initials;
    return CircleAvatar(
      radius: radius.r,
      backgroundColor: primaryOrange.withValues(alpha: 0.12),
      child: initials.isEmpty
          ? Icon(Icons.person_outline_rounded, size: radius.sp, color: primaryOrange)
          : Text(
              initials,
              style: TextStyle(fontSize: (radius * 0.72).sp, fontWeight: FontWeight.w900, color: primaryOrange),
            ),
    );
  }
}

/// "🌐 Website" or "🏬 Connected store".
class CustomerSourceChip extends StatelessWidget {
  final CustomerSummary customer;

  const CustomerSourceChip({super.key, required this.customer});

  @override
  Widget build(BuildContext context) => OrderToneChip(
        label: CustomerUi.kindLabel(customer),
        tone: customer.kind == CustomerSource.external ? 'neutral' : 'info',
        icon: CustomerUi.sourceIcon(customer.kind),
        dense: true,
      );
}

/// Orders, total spent and last order: label over value in three columns,
/// or as three tinted tiles when [tiles] (the detail screen).
class CustomerStats extends StatelessWidget {
  final CustomerSummary customer;
  final bool tiles;

  const CustomerStats({super.key, required this.customer, this.tiles = false});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.shopping_bag_outlined, 'customers_orders'.tr, '${customer.ordersCount}'),
      (Icons.payments_outlined, 'customers_total_spent'.tr, customer.totalSpent?.display ?? '—'),
      (Icons.event_outlined, 'customers_last_order'.tr, PartnerUi.date(customer.lastOrderAt)),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: tiles ? 10.w : 8.w),
          Expanded(
            child: tiles
                ? _StatTile(icon: items[i].$1, label: items[i].$2, value: items[i].$3)
                : _StatText(label: items[i].$2, value: items[i].$3),
          ),
        ],
      ],
    );
  }
}

class _StatText extends StatelessWidget {
  final String label;
  final String value;

  const _StatText({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10.5.sp, color: AppColorsTheme.textMutedColor(context)),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 10.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Icon(icon, size: 15.sp, color: primaryOrange),
          ),
          SizedBox(height: 8.h),
          _StatText(label: label, value: value),
        ],
      ),
    );
  }
}
