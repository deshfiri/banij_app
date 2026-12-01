import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../finance/presentation/widgets/wallet/wallet_top_up_sheet.dart';
import '../model/partner_website_models.dart';
import 'controllers/website_detail_controller.dart';
import 'website_categories_screen.dart';
import 'website_products_screen.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_detail/website_term_card.dart';

/// What the website detail screen's buttons do: confirm, run the write on
/// the [controller], and report the outcome (green toast, or red with the
/// server's message). Keeps the screen to layout only.
class WebsiteDetailActions {
  final BuildContext context;
  final WebsiteDetailController controller;

  const WebsiteDetailActions(this.context, this.controller);

  static const String _notFound = 'This item was not found. It may have been removed.';

  void openProducts(WebsiteDetail website) => WebsiteProductsScreen.open(context, website: website, api: controller.api);

  void openCategories(WebsiteDetail website) =>
      WebsiteCategoriesScreen.open(context, websiteId: website.id, websiteName: website.name, api: controller.api);

  void topUp() => WalletTopUpSheet.show(context, onToppedUp: controller.load);

  Future<void> payCharge(WebsiteCharge charge) async {
    final wallet = controller.detail?.walletAvailable?.display;
    final failed = await _confirmAndRun(
      title: 'Pay this charge?'.tr,
      message: '${charge.typeLabel} · ${charge.amount?.display ?? ''}\n'
          '${'Paid from your wallet.'.tr}${wallet == null ? '' : ' ${'Available'.tr}: $wallet'}',
      confirmLabel: 'Pay'.tr,
      success: 'Charge paid.'.tr,
      action: () => controller.payCharge(charge),
    );
    if (failed == true) _offerTopUp();
  }

  Future<void> renewDomain(WebsiteTerm term) => _renew(
        term,
        title: 'Renew domain?'.tr,
        success: 'Domain renewed.'.tr,
        action: () {
          final domain = controller.detail?.domains.where((d) => d.id == term.id).firstOrNull;
          return domain == null ? Future.value(_notFound) : controller.renewDomain(domain);
        },
      );

  Future<void> renewHosting(WebsiteTerm term) => _renew(
        term,
        title: 'Renew hosting?'.tr,
        success: 'Hosting renewed.'.tr,
        action: () {
          final hosting = controller.detail?.hostings.where((h) => h.id == term.id).firstOrNull;
          return hosting == null ? Future.value(_notFound) : controller.renewHosting(hosting);
        },
      );

  Future<void> sync() => _report(controller.sync(), success: 'Sync started. Your storefront will update shortly.'.tr);

  Future<void> setMaintenance(bool enabled) async {
    if (!enabled) {
      await _confirmAndRun(
        title: 'Turn off maintenance?'.tr,
        message: 'Your storefront will be open to visitors again.'.tr,
        confirmLabel: 'Turn off'.tr,
        success: 'Maintenance mode is off.'.tr,
        action: () => controller.setMaintenance(false),
      );
      return;
    }
    final message = await _askMaintenanceMessage();
    if (message == null) return; // cancelled
    await _report(controller.setMaintenance(true, message: message), success: 'Maintenance mode is on.'.tr);
  }

  Future<void> _renew(
    WebsiteTerm term, {
    required String title,
    required String success,
    required Future<String?> Function() action,
  }) =>
      _confirmAndRun(
        title: title,
        message: '${'Renew'.tr} ${term.title}${term.fee == null ? '' : ' · ${term.fee}'}. ${'Paid from your wallet.'.tr}',
        confirmLabel: 'Renew'.tr,
        success: success,
        action: action,
      );

  /// After a refused payment (usually a short wallet), offer a top-up.
  void _offerTopUp() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Not enough in your wallet? Top up, then pay again.'.tr),
        action: SnackBarAction(label: 'Top up'.tr, textColor: secondaryOrange, onPressed: topUp),
      ),
    );
  }

  /// Optional message for visitors; null when cancelled.
  Future<String?> _askMaintenanceMessage() {
    final input = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Text('Turn on maintenance?'.tr, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: input,
          maxLines: 3,
          maxLength: 255,
          decoration: InputDecoration(hintText: 'Message for visitors (optional)'.tr),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text('Cancel'.tr)),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, input.text),
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
            child: Text('Turn on'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ).whenComplete(input.dispose);
  }

  /// Asks, then runs. Null when cancelled, otherwise whether it failed.
  Future<bool?> _confirmAndRun({
    required String title,
    required String message,
    required String confirmLabel,
    required String success,
    required Future<String?> Function() action,
  }) async {
    final ok = await PartnerUi.confirm(context, title: title, message: message, confirmLabel: confirmLabel);
    if (!ok) return null;
    return _report(action(), success: success);
  }

  /// Shows the outcome; true when the action failed.
  Future<bool> _report(Future<String?> result, {required String success}) async {
    final error = await result;
    if (error == null) {
      ToastUtil.showSuccessMessage(success);
      return false;
    }
    ToastUtil.showErrorMessage(error);
    return true;
  }
}
