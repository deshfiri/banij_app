import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../website/presentation/widgets/partner_ui.dart';
import '../../../../website/presentation/widgets/website_orders/order_ui.dart';
import '../../../model/customer_models.dart';
import '../customer_placeholder.dart';

/// The customer's orders in the store. While loading, a spinner; when the
/// details could not be loaded, or there are no orders, a message in their
/// place (with Try again after a failure).
class CustomerOrdersSection extends StatelessWidget {
  final List<CustomerOrder> orders;
  final bool isLoading;

  /// Why the details could not be loaded; null when they were.
  final String? error;

  /// The server has no such customer for this account.
  final bool notFound;

  /// The store's name, for the "no orders" message.
  final String store;
  final VoidCallback onRetry;

  const CustomerOrdersSection({
    super.key,
    required this.orders,
    required this.isLoading,
    required this.error,
    required this.notFound,
    required this.store,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && orders.isEmpty) {
      return PartnerSectionCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24.h),
          child: const Center(child: CircularProgressIndicator(color: primaryOrange, strokeWidth: 2.5)),
        ),
      );
    }
    if (error != null) {
      return PartnerSectionCard(
        child: CustomerPlaceholder(
          compact: true,
          icon: notFound ? Icons.person_search_outlined : Icons.cloud_off_rounded,
          title: (notFound ? 'customer_unavailable_title' : 'customer_load_failed_title').tr,
          message: notFound ? 'customer_unavailable_body'.tr : error!,
          actionLabel: 'retry'.tr,
          actionIcon: Icons.refresh_rounded,
          onAction: onRetry,
        ),
      );
    }
    if (orders.isEmpty) {
      return PartnerSectionCard(
        child: CustomerPlaceholder(
          compact: true,
          icon: Icons.receipt_long_rounded,
          title: 'customer_no_orders_title'.tr,
          message: store.isEmpty
              ? 'customer_no_orders_body_any'.tr
              : 'customer_no_orders_body'.trParams({'store': store}),
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < orders.length; i++) ...[
          if (i > 0) UIHelper.verticalSpace(10.h),
          _OrderTile(order: orders[i], accentColor: AccentStripCard.accentAt(i)),
        ],
      ],
    );
  }
}

/// One order (see [AccentStripCard]): reference, date and item count, total
/// and status.
class _OrderTile extends StatelessWidget {
  final CustomerOrder order;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const _OrderTile({required this.order, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final items = order.itemsCount;
    return AccentStripCard(
      accentColor: accentColor,
      padding: EdgeInsets.all(12.w),
      radius: 14,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: OrderUi.toneColor(order.statusTone).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.receipt_long_outlined, size: 18.sp, color: OrderUi.toneColor(order.statusTone)),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.reference.isEmpty ? '—' : '#${order.reference}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: main),
                ),
                UIHelper.verticalSpace(3.h),
                Wrap(
                  spacing: 10.w,
                  runSpacing: 2.h,
                  children: [
                    OrderFact(icon: Icons.schedule_rounded, text: PartnerUi.date(order.placedAt)),
                    if (items != null)
                      OrderFact(
                        icon: Icons.inventory_2_outlined,
                        text: items == 1
                            ? 'customer_item_one'.tr
                            : 'customer_items_count'.trParams({'count': '$items'}),
                      ),
                  ],
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                order.total?.display ?? '—',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w900, color: main),
              ),
              if (order.statusLabel.isNotEmpty) ...[
                UIHelper.verticalSpace(4.h),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 120.w),
                  child: OrderToneChip(label: order.statusLabel, tone: order.statusTone, dense: true),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
