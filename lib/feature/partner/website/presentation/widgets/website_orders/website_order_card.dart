import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';
import 'order_ui.dart';

/// One order in the list: reference and status, customer and when, how it
/// is paid, and the total (as the server formats it). A coloured edge shows
/// the status tone at a glance.
class WebsiteOrderCard extends StatelessWidget {
  final WebsiteOrderSummary order;
  final VoidCallback onTap;

  const WebsiteOrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tone = OrderUi.toneColor(order.statusTone);
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final paymentState = OrderUi.paymentState(order.paymentState);
    final radius = BorderRadius.circular(16.r);

    return Container(
      decoration: DashboardCardDecoration.of(context, radius: 16),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: radius,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4.w, color: tone),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '#${order.reference}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w900, color: main),
                                ),
                              ),
                              UIHelper.horizontalSpace(8.w),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 150.w),
                                child: OrderToneChip(label: order.statusLabel, tone: order.statusTone),
                              ),
                            ],
                          ),
                          if (order.storefrontReference != null) ...[
                            UIHelper.verticalSpace(2.h),
                            Text(
                              '${'Store ref'.tr} ${order.storefrontReference}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.sp, color: muted),
                            ),
                          ],
                          UIHelper.verticalSpace(8.h),
                          Row(
                            children: [
                              Flexible(
                                child: OrderFact(
                                  icon: Icons.person_outline_rounded,
                                  text: order.customer ?? 'Guest customer'.tr,
                                ),
                              ),
                              UIHelper.horizontalSpace(10.w),
                              OrderFact(icon: Icons.schedule_rounded, text: PartnerUi.date(order.placedAt)),
                            ],
                          ),
                          Divider(height: 18.h, color: AppColorsTheme.borderColor(context)),
                          Row(
                            children: [
                              Icon(OrderUi.paymentIcon(order.paymentMethod), size: 15.sp, color: muted),
                              UIHelper.horizontalSpace(5.w),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(children: [
                                    TextSpan(text: order.isCod ? 'COD'.tr : 'Online'.tr),
                                    if (paymentState != null)
                                      TextSpan(
                                        text: '  ·  $paymentState',
                                        style: TextStyle(color: OrderUi.toneColor(OrderUi.paymentTone(order.paymentState))),
                                      ),
                                  ]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: muted),
                                ),
                              ),
                              Text(
                                order.total?.display ?? '—',
                                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w900, color: main),
                              ),
                              UIHelper.horizontalSpace(2.w),
                              Icon(Icons.chevron_right_rounded, size: 20.sp, color: muted),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
