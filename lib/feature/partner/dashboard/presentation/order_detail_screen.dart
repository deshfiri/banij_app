import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/error_message.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../../../../providers/dashboard_provider.dart';
import '../model/order_model.dart';
import '../model/wholesale_order_payment_model.dart';
import 'widgets/checkout/checkout_payment_flow.dart';
import 'widgets/order/order_continue_payment_bar.dart';
import 'widgets/order/order_detail_sections.dart';

/// One order: hero summary (number, status, total), progress, payment notice,
/// products, addresses, timeline, totals and invoice. An unpaid order gets a
/// "Continue payment" bar that starts a new payment attempt.
class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _isStartingPayment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DashboardProvider>().fetchOrderDetail(widget.orderId);
    });
  }

  /// `POST /wholesale/orders/{order}/payment` for a new attempt, then the
  /// gateway page and the server's verdict (with Try again), then reloads
  /// the order so its payment state is current.
  Future<void> _continuePayment(String amountText) async {
    if (_isStartingPayment) return;
    setState(() => _isStartingPayment = true);
    WholesaleOrderPayment? payment;
    try {
      payment = (await wholesaleOrderPaymentRxObj.payOrder(widget.orderId)).withOrderId(widget.orderId);
    } catch (e) {
      final message = e.apiErrorMessage;
      ToastUtil.showErrorMessage(message.isNotEmpty ? message : 'Could not start the payment. Please try again.');
    } finally {
      if (mounted) setState(() => _isStartingPayment = false);
    }
    if (payment == null || !mounted) return;
    await CheckoutPaymentFlow.payWholesaleOrder(context, payment, amountText: amountText);
    if (mounted) await context.read<DashboardProvider>().fetchOrderDetail(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild only when the order or its loading flag changes.
    final isLoading = context.select<DashboardProvider, bool>((p) => p.isLoadingOrderDetail);
    final order = context.select<DashboardProvider, OrderItemModel?>((p) => p.selectedOrderModel);
    final data = OrderDetailData.from(order, widget.orderId);
    final timeline = order?.timeline ?? const <OrderTimelineModel>[];
    final showPayBar = !isLoading && order != null && order.canContinuePayment;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        bottomNavigationBar: showPayBar
            ? OrderContinuePaymentBar(
                amountText: data.displayTotal,
                isLoading: _isStartingPayment,
                onContinue: () => _continuePayment(data.displayTotal),
              )
            : null,
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Order Details'.tr,
              onBack: () => Navigator.pop(context),
              bottom: isLoading ? null : OrderDetailHeroSummary(data: data),
            ),
            Expanded(
              child: isLoading
                  ? const OrderDetailShimmer()
                  : SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 30.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OrderSectionTitle('Order progress'.tr),
                          OrderProgressCard(status: order?.status, paymentState: order?.paymentState),
                          UIHelper.verticalSpace(14.h),
                          if (order?.paymentState != null) ...[
                            OrderPaymentBanner(paymentState: order?.paymentState, date: data.date),
                            UIHelper.verticalSpace(22.h),
                          ] else
                            UIHelper.verticalSpace(8.h),
                          OrderSectionTitle('Products'.tr),
                          OrderLinesSection(lines: order?.lines ?? const [], fallbackTotal: data.displayTotal),
                          UIHelper.verticalSpace(12.h),
                          OrderSectionTitle('Addresses'.tr),
                          OrderAddressesRow(billing: order?.addresses?.billing, shipping: order?.addresses?.shipping),
                          UIHelper.verticalSpace(22.h),
                          if (timeline.isNotEmpty) ...[
                            OrderSectionTitle('Order timeline'.tr),
                            OrderTimelineCard(timeline: timeline),
                            UIHelper.verticalSpace(22.h),
                          ],
                          OrderSectionTitle('Summary'.tr),
                          OrderSummaryCard(totals: order?.totals, data: data),
                          UIHelper.verticalSpace(22.h),
                          OrderSectionTitle('Invoice & Billing'.tr),
                          OrderInvoiceCard(data: data, invoice: order?.invoice),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
