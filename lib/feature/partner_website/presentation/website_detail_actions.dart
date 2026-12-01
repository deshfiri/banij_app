import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../../dashboard/presentation/orders_screen.dart';
import '../../finance/presentation/widgets/wallet/wallet_top_up_sheet.dart';
import '../model/partner_website_models.dart';
import 'controllers/website_detail_controller.dart';
import 'website_categories_screen.dart';
import 'website_products_screen.dart';
import 'website_settings_screen.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_detail/website_term_card.dart';

/// What the website detail screen's buttons do: confirm, run the write on
/// the [controller], and report the outcome (green toast, or red with the
/// server's message). Keeps the screen to layout only.
class WebsiteDetailActions {
  final BuildContext context;
  final WebsiteDetailController controller;

  const WebsiteDetailActions(this.context, this.controller);

  static const String _notFound =
      'This item was not found. It may have been removed.';

  void openProducts(WebsiteDetail website) => WebsiteProductsScreen.open(
    context,
    website: website,
    api: controller.api,
  );

  void openCategories(WebsiteDetail website) => WebsiteCategoriesScreen.open(
    context,
    websiteId: website.id,
    websiteName: website.name,
    api: controller.api,
  );

  void openOrders() => OrdersScreen.open(context, 'Website orders'.tr);

  /// Storefront settings; reloads the website afterwards (its name or
  /// maintenance mode may have changed there).
  Future<void> openSettings(WebsiteDetail website) async {
    await WebsiteSettingsScreen.open(
      context,
      websiteId: website.id,
      name: website.name,
      api: controller.api,
    );
    if (context.mounted) await controller.load();
  }

  Future<void> openIntegration(WebsiteDetail website) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => _WebsiteUtilitySheet(
          title: 'Integration'.tr,
          icon: Icons.extension_rounded,
          website: website,
          actions: [
            _SheetAction(
              icon: Icons.copy_rounded,
              label: 'Copy website address'.tr,
              subtitle: website.host,
              onTap: () {
                Clipboard.setData(ClipboardData(text: website.host));
                Navigator.pop(sheetContext);
                ToastUtil.showSuccessMessage('Address copied'.tr);
              },
            ),
            _SheetAction(
              icon: Icons.sync_alt_rounded,
              label: 'Sync store'.tr,
              subtitle: 'Synchronise the storefront now'.tr,
              onTap: () async {
                Navigator.pop(sheetContext);
                await sync();
              },
            ),
          ],
        ),
      );

  void topUp() => WalletTopUpSheet.show(context, onToppedUp: controller.load);

  Future<void> payCharge(WebsiteCharge charge) async {
    final wallet = controller.detail?.walletAvailable?.display;
    final failed = await _confirmAndRun(
      title: 'Pay this charge?'.tr,
      message:
          '${charge.typeLabel} · ${charge.amount?.display ?? ''}\n'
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
      final domain = controller.detail?.domains
          .where((d) => d.id == term.id)
          .firstOrNull;
      return domain == null
          ? Future.value(_notFound)
          : controller.renewDomain(domain);
    },
  );

  Future<void> renewHosting(WebsiteTerm term) => _renew(
    term,
    title: 'Renew hosting?'.tr,
    success: 'Hosting renewed.'.tr,
    action: () {
      final hosting = controller.detail?.hostings
          .where((h) => h.id == term.id)
          .firstOrNull;
      return hosting == null
          ? Future.value(_notFound)
          : controller.renewHosting(hosting);
    },
  );

  Future<void> sync() => _report(
    controller.sync(),
    success: 'Sync started. Your storefront will update shortly.'.tr,
  );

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
    await _report(
      controller.setMaintenance(true, message: message),
      success: 'Maintenance mode is on.'.tr,
    );
  }

  Future<void> _renew(
    WebsiteTerm term, {
    required String title,
    required String success,
    required Future<String?> Function() action,
  }) => _confirmAndRun(
    title: title,
    message:
        '${'Renew'.tr} ${term.title}${term.fee == null ? '' : ' · ${term.fee}'}. ${'Paid from your wallet.'.tr}',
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
        action: SnackBarAction(
          label: 'Top up'.tr,
          textColor: secondaryOrange,
          onPressed: topUp,
        ),
      ),
    );
  }

  /// Optional message for visitors; null when cancelled.
  Future<String?> _askMaintenanceMessage() => PartnerUi.askMaintenanceMessage(context);

  /// Asks, then runs. Null when cancelled, otherwise whether it failed.
  Future<bool?> _confirmAndRun({
    required String title,
    required String message,
    required String confirmLabel,
    required String success,
    required Future<String?> Function() action,
  }) async {
    final ok = await PartnerUi.confirm(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
    );
    if (!ok) return null;
    return _report(action(), success: success);
  }

  /// Shows the outcome; true when the action failed.
  Future<bool> _report(
    Future<String?> result, {
    required String success,
  }) async {
    final error = await result;
    if (error == null) {
      ToastUtil.showSuccessMessage(success);
      return false;
    }
    ToastUtil.showErrorMessage(error);
    return true;
  }
}

class _SheetAction {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });
}

class _WebsiteUtilitySheet extends StatelessWidget {
  final String title;
  final IconData icon;
  final WebsiteDetail website;
  final List<_SheetAction> actions;

  const _WebsiteUtilitySheet({
    required this.title,
    required this.icon,
    required this.website,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    return SafeArea(
      top: false,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 680),
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColorsTheme.borderColor(context),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Row(
              children: [
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: primaryOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon, color: primaryOrange),
                ),
                UIHelper.horizontalSpace(10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w900,
                          color: main,
                        ),
                      ),
                      UIHelper.verticalSpace(2.h),
                      Text(
                        website.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.sp, color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close'.tr,
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: muted),
                ),
              ],
            ),
            UIHelper.verticalSpace(14.h),
            for (final action in actions) ...[
              Material(
                color: AppColorsTheme.innerCardBg(context),
                borderRadius: BorderRadius.circular(14.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.r),
                  onTap: action.onTap,
                  child: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: Row(
                      children: [
                        Icon(action.icon, size: 20.sp, color: primaryOrange),
                        UIHelper.horizontalSpace(10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                action.label,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w800,
                                  color: main,
                                ),
                              ),
                              if (action.subtitle.isNotEmpty) ...[
                                UIHelper.verticalSpace(2.h),
                                Text(
                                  action.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: muted),
                      ],
                    ),
                  ),
                ),
              ),
              UIHelper.verticalSpace(8.h),
            ],
          ],
        ),
      ),
    );
  }
}
