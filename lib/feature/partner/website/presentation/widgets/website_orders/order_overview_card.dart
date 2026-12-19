import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';
import 'order_ui.dart';

/// Top of an order: the total, how it is paid, where it stands on the
/// fulfilment, delivery and courier tracks, the customer's confirmation,
/// and the key dates.
class OrderOverviewCard extends StatelessWidget {
  final WebsiteOrderDetail order;

  const OrderOverviewCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = order.summary;
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final paymentState = order.payment?.state ?? s.paymentState;
    final paymentLabel = OrderUi.paymentState(paymentState);
    final method = order.payment?.method ?? s.paymentMethod;
    final tracks = [
      (Icons.inventory_2_outlined, 'Fulfilment'.tr, order.fulfillment),
      (Icons.local_shipping_outlined, 'Delivery'.tr, order.delivery),
      (Icons.two_wheeler_rounded, 'Courier'.tr, order.courier),
    ].where((t) => t.$3 != null).toList();

    return Container(
      decoration: DashboardCardDecoration.of(context, radius: 20),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order total'.tr, style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: muted)),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      order.totals.total?.display ?? s.total?.display ?? '—',
                      style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w900, color: main, height: 1.15),
                    ),
                    UIHelper.verticalSpace(4.h),
                    Text(
                      '${order.lines.fold<int>(0, (n, l) => n + l.quantity)} ${'items'.tr} · ${PartnerUi.dateTime(s.placedAt)}',
                      style: TextStyle(fontSize: 11.5.sp, color: muted),
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(Icons.receipt_long_rounded, color: Colors.white, size: 22.sp),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              OrderToneChip(label: OrderUi.paymentMethod(method), tone: 'neutral', icon: OrderUi.paymentIcon(method)),
              if (paymentLabel != null) OrderToneChip(label: paymentLabel, tone: OrderUi.paymentTone(paymentState)),
              if (s.storefrontReference != null)
                OrderToneChip(label: '${'Store ref'.tr} ${s.storefrontReference}', tone: 'neutral', icon: Icons.tag_rounded),
            ],
          ),
          if (tracks.isNotEmpty) ...[
            UIHelper.verticalSpace(14.h),
            Container(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColorsTheme.innerCardBg(context),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColorsTheme.borderColor(context)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    for (var i = 0; i < tracks.length; i++) ...[
                      if (i > 0) VerticalDivider(width: 1, thickness: 1, color: AppColorsTheme.borderColor(context)),
                      Expanded(child: _Track(icon: tracks[i].$1, title: tracks[i].$2, state: tracks[i].$3!)),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (order.confirmation case final confirmation?) ...[
            UIHelper.verticalSpace(10.h),
            _Line(
              icon: Icons.verified_user_outlined,
              color: OrderUi.toneColor(_toneOf(confirmation.tone)),
              text: [
                '${'Customer confirmation'.tr}: ${confirmation.label}',
                if (confirmation.at != null) PartnerUi.dateTime(confirmation.at),
              ].join(' · '),
            ),
          ],
          if (paymentState == 'awaiting' && order.payment?.expiresAt != null) ...[
            UIHelper.verticalSpace(8.h),
            _Line(
              icon: Icons.timer_outlined,
              color: warningYellow,
              text: '${'Payment window closes'.tr} ${PartnerUi.dateTime(order.payment!.expiresAt)}',
            ),
          ],
          if (order.paidAt != null) ...[
            UIHelper.verticalSpace(8.h),
            _Line(icon: Icons.check_circle_outline_rounded, color: successGreen, text: '${'Paid'.tr} ${PartnerUi.dateTime(order.paidAt)}'),
          ],
          if (order.cancelledAt != null) ...[
            UIHelper.verticalSpace(8.h),
            _Line(icon: Icons.cancel_outlined, color: errorRed, text: '${'Cancelled'.tr} ${PartnerUi.dateTime(order.cancelledAt)}'),
          ],
        ],
      ),
    );
  }

  /// A confirmation's tone may be a status word ("verified", "pending").
  static String _toneOf(String tone) {
    if (const {'success', 'warning', 'danger', 'info', 'neutral'}.contains(tone)) return tone;
    if (RegExp('verif|confirm|success|done').hasMatch(tone)) return 'success';
    if (RegExp('fail|reject|expire').hasMatch(tone)) return 'danger';
    if (RegExp('pend|wait|sent').hasMatch(tone)) return 'warning';
    return 'neutral';
  }
}

class _Track extends StatelessWidget {
  final IconData icon;
  final String title;
  final OrderTone state;

  const _Track({required this.icon, required this.title, required this.state});

  @override
  Widget build(BuildContext context) {
    final color = OrderUi.toneColor(state.tone);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        children: [
          Icon(icon, size: 18.sp, color: color),
          UIHelper.verticalSpace(4.h),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMutedColor(context)),
          ),
          UIHelper.verticalSpace(2.h),
          Text(
            state.label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: color, height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Line({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15.sp, color: color),
        UIHelper.horizontalSpace(6.w),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMainColor(context))),
        ),
      ],
    );
  }
}
