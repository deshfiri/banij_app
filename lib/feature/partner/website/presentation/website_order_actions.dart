import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../helpers/toast.dart';
import '../model/website_order_models.dart';
import 'controllers/website_order_detail_controller.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_orders/return_request_sheet.dart';

/// What the order detail screen's buttons do: confirm, run the write on the
/// [controller] and report the outcome (green toast, or red with the
/// server's message). Keeps the screen to layout only.
class WebsiteOrderActions {
  final BuildContext context;
  final WebsiteOrderDetailController controller;

  const WebsiteOrderActions(this.context, this.controller);

  /// Cancels an unpaid order (shown only when `can.cancel`).
  Future<void> cancelOrder() async {
    final order = controller.order;
    if (order == null) return;
    final ok = await PartnerUi.confirm(
      context,
      title: 'Cancel this order?'.tr,
      message: '#${order.summary.reference}\n${'Only unpaid orders can be cancelled. This cannot be undone.'.tr}',
      confirmLabel: 'Cancel order'.tr,
      destructive: true,
    );
    if (!ok) return;
    _report(await controller.cancel(), success: 'Order cancelled.'.tr);
  }

  /// Asks for a return for the customer (shown only when
  /// `can.request_return`).
  Future<void> requestReturn() async {
    final order = controller.order;
    if (order == null) return;
    if (order.returnable.returnableLines.isEmpty) {
      ToastUtil.showErrorMessage(order.returnable.refusal ?? 'No items on this order can be returned.'.tr);
      return;
    }
    final sent = await ReturnRequestSheet.show(
      context,
      order: order,
      idempotencyKey: controller.returnKey,
      onSubmit: controller.requestReturn,
    );
    if (sent) ToastUtil.showSuccessMessage('Return requested.'.tr);
  }

  /// Withdraws a return before the goods come back.
  Future<void> withdrawReturn(OrderReturn ret) async {
    final ok = await PartnerUi.confirm(
      context,
      title: 'Withdraw this return?'.tr,
      message: 'The return request is closed and the order stays as it is.'.tr,
      confirmLabel: 'Withdraw'.tr,
      destructive: true,
    );
    if (!ok) return;
    _report(await controller.cancelReturn(ret), success: 'Return withdrawn.'.tr);
  }

  Future<void> call(String mobile) async {
    final uri = Uri(scheme: 'tel', path: mobile.replaceAll(RegExp(r'[^0-9+]'), ''));
    try {
      if (await launchUrl(uri)) return;
    } catch (_) {}
    await copy(mobile, 'Mobile number'.tr);
  }

  Future<void> copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    ToastUtil.showSuccessMessage('@what copied'.trParams({'what': what}));
  }

  void _report(String? error, {required String success}) {
    if (error == null) {
      ToastUtil.showSuccessMessage(success);
    } else {
      ToastUtil.showErrorMessage(error);
    }
  }
}
