import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_shell.dart';
import '../../../constants/color.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import 'controllers/website_detail_controller.dart';
import 'website_detail_actions.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_detail/website_billing_card.dart';
import 'widgets/website_detail/website_manage_actions.dart';
import 'widgets/website_detail/website_overview_card.dart';
import 'widgets/website_detail/website_storefront_card.dart';
import 'widgets/website_detail/website_term_card.dart';

/// One partner website (step 3 of the partner websites guide), in sections:
/// overview, Manage store (products, categories), Billing (wallet and
/// charges), Domain & hosting (renewals), Storefront (connection, Sync now,
/// maintenance) and Activity. State lives in [WebsiteDetailController]; what
/// the buttons do in [WebsiteDetailActions]. Writes show the website they
/// return straight away.
class WebsiteDetailScreen extends StatelessWidget {
  final String websiteId;

  /// Shown in the header while the website loads.
  final String? initialName;
  final String? initialHost;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const WebsiteDetailScreen({
    super.key,
    required this.websiteId,
    this.initialName,
    this.initialHost,
    this.api,
  });

  static Future<void> open(
    BuildContext context, {
    required String websiteId,
    String? name,
    String? host,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebsiteDetailScreen(
          websiteId: websiteId,
          initialName: name,
          initialHost: host,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteDetailController(websiteId, api: api)..load(),
      child: _WebsiteDetailView(
        initialName: initialName,
        initialHost: initialHost,
      ),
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
                  : HeroStatusPill(
                      label: website.statusLabel,
                      tone: website.status,
                    ),
            ),
            Expanded(child: _body(context, controller, website)),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WebsiteDetailController controller,
    WebsiteDetail? website,
  ) {
    if (website == null) {
      if (controller.isLoading || controller.error == null) {
        return const Center(
          child: CircularProgressIndicator(color: primaryOrange),
        );
      }
      return PartnerErrorView(
        message: controller.error!,
        onRetry: controller.load,
      );
    }

    final actions = WebsiteDetailActions(context, controller);
    final canManage = website.can.manage;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
        children: [
          WebsiteOverviewCard(website: website),
          WebsiteNoticeBanner(website: website),
          if (canManage) ...[
            PartnerSectionHeader(title: 'Manage store'.tr),
            WebsiteManageActions(
              onProducts: () => actions.openProducts(website),
              onCategories: () => actions.openCategories(website),
              onOrders: () => actions.openOrders(),
              onSettings: () => actions.openSettings(website),
              onIntegration: () => actions.openIntegration(website),
            ),
          ],
          PartnerSectionHeader(title: 'Billing'.tr),
          WebsiteBillingCard(
            website: website,
            isBusy: controller.isBusy,
            onPay: actions.payCharge,
            onTopUp: actions.topUp,
          ),
          PartnerSectionHeader(title: 'Domain & hosting'.tr),
          WebsiteTermCard(
            title: 'Domain'.tr,
            icon: Icons.language_rounded,
            terms: [for (final d in website.domains) WebsiteTerm.domain(d)],
            emptyText: 'No domain term yet.'.tr,
            canRenew: website.can.pay,
            isBusy: controller.isBusy,
            onRenew: actions.renewDomain,
          ),
          UIHelper.verticalSpace(12.h),
          WebsiteTermCard(
            title: 'Hosting'.tr,
            icon: Icons.dns_rounded,
            terms: [for (final h in website.hostings) WebsiteTerm.hosting(h)],
            emptyText: 'No hosting term has started yet.'.tr,
            canRenew: website.can.pay,
            isBusy: controller.isBusy,
            onRenew: actions.renewHosting,
          ),
          PartnerSectionHeader(title: 'Storefront'.tr),
          WebsiteStorefrontCard(
            website: website,
            syncing: controller.isBusy('sync'),
            maintenanceBusy: controller.isBusy('maintenance'),
            onSync: canManage ? actions.sync : null,
            onMaintenanceChanged: canManage ? actions.setMaintenance : null,
          ),
          if (website.history.isNotEmpty) ...[
            PartnerSectionHeader(title: 'Activity'.tr),
            WebsiteActivityCard(website: website),
          ],
        ],
      ),
    );
  }
}
