import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_shell.dart';
import '../../../../constants/color.dart';
import '../data/partner_website_api.dart';
import '../model/website_order_models.dart';
import 'controllers/website_order_detail_controller.dart';
import 'website_order_actions.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_orders/order_action_bar.dart';
import 'widgets/website_orders/order_activity_card.dart';
import 'widgets/website_orders/order_customer_card.dart';
import 'widgets/website_orders/order_delivery_card.dart';
import 'widgets/website_orders/order_items_card.dart';
import 'widgets/website_orders/order_overview_card.dart';
import 'widgets/website_orders/order_returns_card.dart';
import 'widgets/website_orders/order_ui.dart';

/// One website order (step 7 of the partner websites guide): overview,
/// items and totals, customer and addresses, parcels and tracking, returns
/// and activity. Cancel order (unpaid only, `can.cancel`) and Request return
/// (`can.request_return`) sit in a bar at the bottom. State lives in
/// [WebsiteOrderDetailController]; what the buttons do in
/// [WebsiteOrderActions].
class WebsiteOrderDetailScreen extends StatelessWidget {
  final String websiteId;
  final String orderId;
  final PartnerWebsiteApi? api;
  final ValueChanged<WebsiteOrderSummary>? onChanged;

  const WebsiteOrderDetailScreen({super.key, required this.websiteId, required this.orderId, this.api, this.onChanged});

  static Future<void> open(
    BuildContext context, {
    required String websiteId,
    required String orderId,
    PartnerWebsiteApi? api,
    ValueChanged<WebsiteOrderSummary>? onChanged,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebsiteOrderDetailScreen(websiteId: websiteId, orderId: orderId, api: api, onChanged: onChanged),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteOrderDetailController(websiteId, orderId, api: api, onChanged: onChanged)..load(),
      child: const _OrderDetailView(),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WebsiteOrderDetailController>();
    final order = controller.order;
    final actions = WebsiteOrderActions(context, controller);
    final s = order?.summary;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: s == null ? 'Order'.tr : '#${s.reference}',
              subtitle: s == null ? null : [s.customer ?? 'Guest customer'.tr, PartnerUi.date(s.placedAt)].join(' · '),
              badge: s == null || s.statusLabel.isEmpty
                  ? null
                  : HeroStatusPill(label: s.statusLabel, tone: OrderUi.heroTone(s.statusTone)),
            ),
            Expanded(child: _body(context, controller, order, actions)),
          ],
        ),
        bottomNavigationBar: order == null || !(order.canCancel || order.canRequestReturn)
            ? null
            : OrderActionBar(
                canCancel: order.canCancel,
                canReturn: order.canRequestReturn,
                cancelling: controller.isBusy('cancel'),
                returning: controller.isBusy('return'),
                onCancel: actions.cancelOrder,
                onReturn: actions.requestReturn,
              ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WebsiteOrderDetailController controller,
    WebsiteOrderDetail? order,
    WebsiteOrderActions actions,
  ) {
    if (order == null) {
      if (controller.isLoading || controller.error == null) {
        return const Center(child: CircularProgressIndicator(color: primaryOrange));
      }
      return PartnerErrorView(message: controller.error!, onRetry: controller.load);
    }

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
        children: [
          OrderOverviewCard(order: order),
          PartnerSectionHeader(title: '${'Items'.tr} (${order.lines.length})'),
          OrderItemsCard(order: order),
          PartnerSectionHeader(title: 'Customer'.tr),
          OrderCustomerCard(order: order, onCall: actions.call, onCopy: actions.copy),
          PartnerSectionHeader(title: 'Parcels & tracking'.tr),
          OrderDeliveryCard(order: order, onCopy: actions.copy),
          if (OrderReturnsCard.hasContent(order)) ...[
            PartnerSectionHeader(title: 'Returns'.tr),
            OrderReturnsCard(order: order, isBusy: controller.isBusy, onWithdraw: actions.withdrawReturn),
          ],
          if (order.activity.isNotEmpty) ...[
            PartnerSectionHeader(title: 'Activity'.tr),
            OrderActivityCard(order: order),
          ],
        ],
      ),
    );
  }
}
