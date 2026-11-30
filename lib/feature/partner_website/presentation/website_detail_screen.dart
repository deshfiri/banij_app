import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_shell.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../../finance/presentation/widgets/wallet/wallet_top_up_sheet.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import 'controllers/website_detail_controller.dart';
import 'website_categories_screen.dart';
import 'website_products_screen.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_detail_sections.dart';

/// One partner website (step 3 of the partner websites guide): status,
/// manage (products, categories), charges paid from the wallet, domain and
/// hosting renewals, connection with Sync now, maintenance mode and
/// history. Writes show the website they return straight away.
class WebsiteDetailScreen extends StatelessWidget {
  final String websiteId;

  /// Shown in the header while the website loads.
  final String? initialName;
  final String? initialHost;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const WebsiteDetailScreen({super.key, required this.websiteId, this.initialName, this.initialHost, this.api});

  static Future<void> open(BuildContext context, {required String websiteId, String? name, String? host}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WebsiteDetailScreen(websiteId: websiteId, initialName: name, initialHost: host)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteDetailController(websiteId, api: api)..load(),
      child: _WebsiteDetailView(initialName: initialName, initialHost: initialHost),
    );
  }
}

class _WebsiteDetailView extends StatelessWidget {
  final String? initialName;
  final String? initialHost;

  const _WebsiteDetailView({this.initialName, this.initialHost});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WebsiteDetailController>();
    final website = controller.detail;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: website?.name ?? initialName ?? 'Website'.tr,
              subtitle: website?.host ?? initialHost,
              badge: website == null || website.statusLabel.isEmpty
                  ? null
                  : HeroStatusPill(label: website.statusLabel, tone: website.status),
            ),
            Expanded(child: _body(context, controller, website)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WebsiteDetailController controller, WebsiteDetail? website) {
    if (website == null) {
      if (controller.isLoading || controller.error == null) {
        return const Center(child: CircularProgressIndicator(color: primaryOrange));
      }
      return PartnerErrorView(message: controller.error!, onRetry: controller.load);
    }

    final gap = UIHelper.verticalSpace(14.h);
    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.load,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
        children: [
          WebsiteNoticeBanner(website: website),
          if (website.can.manage) ...[
            WebsiteManageGrid(
              onProducts: () => WebsiteProductsScreen.open(context, website: website, api: controller.api),
              onCategories: () => WebsiteCategoriesScreen.open(context, websiteId: website.id, websiteName: website.name, api: controller.api),
            ),
            gap,
          ],
          WebsiteChargesCard(
            website: website,
            isBusy: controller.isBusy,
            onPay: (charge) => _payCharge(context, controller, charge),
            onTopUp: () => WalletTopUpSheet.show(context, onToppedUp: controller.load),
          ),
          gap,
          WebsiteDomainsCard(
            website: website,
            isBusy: controller.isBusy,
            onRenew: (domain) => _confirmAndRun(
              context,
              title: 'Renew domain?'.tr,
              message: '${'Renew'.tr} ${domain.domain}${domain.fee == null ? '' : ' · ${domain.fee!.display}'}. ${'Paid from your wallet.'.tr}',
              confirmLabel: 'Renew'.tr,
              success: 'Domain renewed.'.tr,
              action: () => controller.renewDomain(domain),
            ),
          ),
          gap,
          WebsiteHostingsCard(
            website: website,
            isBusy: controller.isBusy,
            onRenew: (hosting) => _confirmAndRun(
              context,
              title: 'Renew hosting?'.tr,
              message: '${'Renew'.tr} ${hosting.plan}${hosting.fee == null ? '' : ' · ${hosting.fee!.display}'}. ${'Paid from your wallet.'.tr}',
              confirmLabel: 'Renew'.tr,
              success: 'Hosting renewed.'.tr,
              action: () => controller.renewHosting(hosting),
            ),
          ),
          gap,
          WebsiteConnectionCard(
            website: website,
            syncing: controller.isBusy('sync'),
            onSync: website.can.manage ? () => _report(controller.sync(), success: 'Sync started. Your storefront will update shortly.'.tr) : null,
          ),
          if (website.can.manage) ...[
            gap,
            WebsiteMaintenanceCard(
              website: website,
              busy: controller.isBusy('maintenance'),
              onChanged: (enabled) => _setMaintenance(context, controller, enabled),
            ),
          ],
          if (website.history.isNotEmpty) ...[gap, WebsiteHistoryCard(website: website)],
        ],
      ),
    );
  }

  Future<void> _payCharge(BuildContext context, WebsiteDetailController controller, WebsiteCharge charge) async {
    final wallet = controller.detail?.walletAvailable?.display;
    await _confirmAndRun(
      context,
      title: 'Pay this charge?'.tr,
      message: '${charge.typeLabel} · ${charge.amount?.display ?? ''}\n'
          '${'Paid from your wallet.'.tr}${wallet == null ? '' : ' ${'Available'.tr}: $wallet'}',
      confirmLabel: 'Pay'.tr,
      success: 'Charge paid.'.tr,
      action: () => controller.payCharge(charge),
      onError: () => _offerTopUp(context, controller),
    );
  }

  /// After a refused payment (usually a short wallet), offer a top-up.
  void _offerTopUp(BuildContext context, WebsiteDetailController controller) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Not enough in your wallet? Top up, then pay again.'.tr),
        action: SnackBarAction(
          label: 'Top up'.tr,
          textColor: secondaryOrange,
          onPressed: () => WalletTopUpSheet.show(context, onToppedUp: controller.load),
        ),
      ),
    );
  }

  Future<void> _setMaintenance(BuildContext context, WebsiteDetailController controller, bool enabled) async {
    if (!enabled) {
      await _confirmAndRun(
        context,
        title: 'Turn off maintenance?'.tr,
        message: 'Your storefront will be open to visitors again.'.tr,
        confirmLabel: 'Turn off'.tr,
        success: 'Maintenance mode is off.'.tr,
        action: () => controller.setMaintenance(false),
      );
      return;
    }
    final message = await _askMaintenanceMessage(context);
    if (message == null) return; // cancelled
    await _report(controller.setMaintenance(true, message: message), success: 'Maintenance mode is on.'.tr);
  }

  /// Optional message for visitors; null when cancelled.
  Future<String?> _askMaintenanceMessage(BuildContext context) {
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

  Future<void> _confirmAndRun(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String success,
    required Future<String?> Function() action,
    VoidCallback? onError,
  }) async {
    final ok = await PartnerUi.confirm(context, title: title, message: message, confirmLabel: confirmLabel);
    if (!ok) return;
    final failed = await _report(action(), success: success);
    if (failed) onError?.call();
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
