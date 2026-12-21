import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/partner_website_models.dart' show Money;
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';
import 'order_ui.dart';

/// What was ordered (each line with quantity × unit price and its stock
/// hold), then the totals exactly as the server sends them.
class OrderItemsCard extends StatelessWidget {
  final WebsiteOrderDetail order;

  const OrderItemsCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final border = AppColorsTheme.borderColor(context);
    final t = order.totals;

    return PartnerSectionCard(
      accentColor: AccentStripCard.accentAt(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (order.lines.isEmpty)
            PartnerEmptyLine('No items on this order.'.tr)
          else
            for (var i = 0; i < order.lines.length; i++) ...[
              if (i > 0) Divider(height: 20.h, color: border),
              _LineRow(line: order.lines[i]),
            ],
          UIHelper.verticalSpace(14.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                if (t.subtotal != null) _TotalRow(label: 'Subtotal'.tr, money: t.subtotal!),
                if (OrderTotals.shows(t.discount)) _TotalRow(label: 'Discount'.tr, money: t.discount!, color: successGreen),
                if (t.delivery != null) _TotalRow(label: 'Delivery'.tr, money: t.delivery!),
                if (OrderTotals.shows(t.tax)) _TotalRow(label: 'Tax'.tr, money: t.tax!),
                if (t.total != null) ...[
                  Divider(height: 16.h, color: border),
                  _TotalRow(label: 'Total'.tr, money: t.total!, strong: true),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  final OrderLine line;

  const _LineRow({required this.line});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final reservation = OrderUi.reservation(line.reservationStatus);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primaryOrange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            '×${line.quantity}',
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900, color: primaryOrange),
          ),
        ),
        UIHelper.horizontalSpace(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: main, height: 1.25),
              ),
              UIHelper.verticalSpace(3.h),
              Text(
                [
                  if (line.variant != null) line.variant!,
                  if (line.sku.isNotEmpty) '${'SKU'.tr} ${line.sku}',
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.sp, color: muted),
              ),
              if (line.unitPrice != null) ...[
                UIHelper.verticalSpace(2.h),
                Text(
                  '${line.quantity} × ${line.unitPrice!.display}',
                  style: TextStyle(fontSize: 11.sp, color: muted),
                ),
              ],
              if (reservation != null) ...[
                UIHelper.verticalSpace(5.h),
                OrderToneChip(
                  label: line.reservationStatus == 'active' && line.reservationExpiresAt != null
                      ? '${reservation.$1} · ${'until'.tr} ${PartnerUi.dateTime(line.reservationExpiresAt)}'
                      : reservation.$1,
                  tone: reservation.$2,
                  icon: Icons.inventory_outlined,
                  dense: true,
                ),
              ],
            ],
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        Text(
          line.total?.display ?? '—',
          style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w900, color: main),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final Money money;
  final bool strong;
  final Color? color;

  const _TotalRow({required this.label, required this.money, this.strong = false, this.color});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: strong ? 14.sp : 12.5.sp,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w500,
                color: strong ? main : AppColorsTheme.textMutedColor(context),
              ),
            ),
          ),
          Text(
            money.display, // as the server formats it (a discount may carry its own sign)
            style: TextStyle(
              fontSize: strong ? 16.sp : 12.5.sp,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
              color: color ?? (strong ? primaryOrange : main),
            ),
          ),
        ],
      ),
    );
  }
}
