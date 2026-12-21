import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';
import 'order_ui.dart';

/// Each parcel: who carries it, its tracking number (copyable), its state,
/// and what the courier has reported, newest first.
class OrderDeliveryCard extends StatelessWidget {
  final WebsiteOrderDetail order;
  final void Function(String text, String what) onCopy;

  const OrderDeliveryCard({super.key, required this.order, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    return PartnerSectionCard(
      accentColor: AccentStripCard.accentAt(1),
      child: order.shipments.isEmpty
          ? Row(
              children: [
                Icon(Icons.inventory_2_outlined, size: 18.sp, color: AppColorsTheme.textMutedColor(context)),
                UIHelper.horizontalSpace(8.w),
                Expanded(child: PartnerEmptyLine('No parcel yet. It appears here once the order is packed and handed to a courier.'.tr)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < order.shipments.length; i++) ...[
                  if (i > 0) Divider(height: 28.h, color: AppColorsTheme.borderColor(context)),
                  _Parcel(shipment: order.shipments[i], onCopy: onCopy),
                ],
              ],
            ),
    );
  }
}

class _Parcel extends StatelessWidget {
  final OrderShipment shipment;
  final void Function(String text, String what) onCopy;

  const _Parcel({required this.shipment, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final border = AppColorsTheme.borderColor(context);
    final events = shipment.events.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
              child: Icon(Icons.local_shipping_rounded, size: 18.sp, color: primaryOrange),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shipment.courier.isEmpty ? 'Courier'.tr : shipment.courier,
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w900, color: main),
                  ),
                  if (shipment.reference.isNotEmpty)
                    Text('${'Parcel'.tr} ${shipment.reference}', style: TextStyle(fontSize: 11.sp, color: muted)),
                ],
              ),
            ),
            if (shipment.statusLabel.isNotEmpty) OrderToneChip(label: shipment.statusLabel, tone: shipment.statusTone),
          ],
        ),
        if (shipment.trackingNumber != null) ...[
          UIHelper.verticalSpace(10.h),
          Container(
            padding: EdgeInsets.only(left: 12.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Icon(Icons.qr_code_2_rounded, size: 16.sp, color: muted),
                UIHelper.horizontalSpace(8.w),
                Text('${'Tracking'.tr}  ', style: TextStyle(fontSize: 11.5.sp, color: muted)),
                Expanded(
                  child: SelectableText(
                    shipment.trackingNumber!,
                    maxLines: 1,
                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, letterSpacing: 0.3, color: main),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy'.tr,
                  onPressed: () => onCopy(shipment.trackingNumber!, 'Tracking number'.tr),
                  icon: Icon(Icons.copy_rounded, size: 16.sp, color: primaryOrange),
                ),
              ],
            ),
          ),
        ],
        if (events.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          for (var i = 0; i < events.length; i++)
            _EventRow(event: events[i], first: i == 0, last: i == events.length - 1, tone: shipment.statusTone),
        ],
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  final ShipmentEvent event;
  final bool first;
  final bool last;
  final String tone;

  const _EventRow({required this.event, required this.first, required this.last, required this.tone});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final dot = first ? OrderUi.toneColor(tone) : muted.withValues(alpha: 0.5);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 16.w,
            child: Column(
              children: [
                UIHelper.verticalSpace(3.h),
                Container(width: 9.w, height: 9.w, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                if (!last) Expanded(child: Container(width: 2, color: AppColorsTheme.borderColor(context))),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      event.label,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: first ? FontWeight.w800 : FontWeight.w500,
                        color: first ? AppColorsTheme.textMainColor(context) : muted,
                      ),
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Text(PartnerUi.dateTime(event.at), style: TextStyle(fontSize: 10.5.sp, color: muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
