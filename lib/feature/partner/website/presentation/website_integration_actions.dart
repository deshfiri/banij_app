import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../helpers/toast.dart';
import '../model/website_integration_models.dart';
import 'controllers/website_integration_controller.dart';

/// What the integration screen's buttons do: run the action on the
/// [controller] and report the outcome (green toast, or red with the
/// server's message, such as a second sync inside the minute).
class WebsiteIntegrationActions {
  final BuildContext context;
  final WebsiteIntegrationController controller;

  const WebsiteIntegrationActions(this.context, this.controller);

  Future<void> retry(IntegrationDelivery delivery) async =>
      _report(await controller.retry(delivery), success: 'Delivery sent again.'.tr);

  Future<void> sync() async =>
      _report(await controller.sync(), success: 'Sync started. Your storefront will update shortly.'.tr);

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
