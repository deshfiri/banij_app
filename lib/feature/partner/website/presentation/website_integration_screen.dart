import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import '../model/website_integration_models.dart';
import 'controllers/website_integration_controller.dart';
import 'website_integration_actions.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_integration/integration_overview_card.dart';
import 'widgets/website_integration/integration_sections.dart';
import 'widgets/website_settings/settings_section.dart';

/// Storefront connection (step 8 of the partner websites guide), read-only
/// with two actions: connection state and Sync now, then Credentials,
/// Webhook, Failed synchronisation (with Retry), Recent deliveries and
/// Recent calls. Staff issue credentials and set up the webhook; the app
/// cannot create or rotate them. State lives in
/// [WebsiteIntegrationController]; what the buttons do in
/// [WebsiteIntegrationActions].
class WebsiteIntegrationScreen extends StatelessWidget {
  final String websiteId;
  final String? websiteName;

  /// From the website detail: when the storefront first connected, its
  /// health and last sync.
  final DateTime? connectedAt;
  final String? healthLabel;
  final DateTime? lastSyncedAt;
  final bool canSync;
  final PartnerWebsiteApi? api;

  const WebsiteIntegrationScreen({
    super.key,
    required this.websiteId,
    this.websiteName,
    this.connectedAt,
    this.healthLabel,
    this.lastSyncedAt,
    this.canSync = true,
    this.api,
  });

  static Future<void> open(BuildContext context, {required WebsiteDetail website, PartnerWebsiteApi? api}) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebsiteIntegrationScreen(
          websiteId: website.id,
          websiteName: website.name,
          connectedAt: website.apiConnectedAt,
          healthLabel: website.healthLabel,
          lastSyncedAt: website.lastSyncedAt,
          canSync: website.can.manage,
          api: api,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteIntegrationController(websiteId, api: api)..load(),
      child: _IntegrationView(screen: this),
    );
  }
}

class _IntegrationView extends StatelessWidget {
  final WebsiteIntegrationScreen screen;

  const _IntegrationView({required this.screen});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WebsiteIntegrationController>();
    final integration = controller.integration;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Integration'.tr,
              subtitle: screen.websiteName ?? 'How your storefront connects to Banij.'.tr,
            ),
            Expanded(child: _body(context, controller, integration)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WebsiteIntegrationController controller, WebsiteIntegration? integration) {
    if (integration == null) {
      if (controller.isLoading || controller.error == null) {
        return const Center(child: CircularProgressIndicator(color: primaryOrange));
      }
      return PartnerErrorView(message: controller.error!, onRetry: controller.load);
    }

    final actions = WebsiteIntegrationActions(context, controller);
    Widget gap() => UIHelper.verticalSpace(14.h);

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
        children: [
          IntegrationOverviewCard(
            connectedAt: screen.connectedAt,
            healthLabel: screen.healthLabel,
            lastSyncedAt: screen.lastSyncedAt,
            apiBase: integration.apiBase,
            syncing: controller.isBusy('sync'),
            syncStartedAt: controller.syncedAt,
            onSync: screen.canSync ? actions.sync : null,
            onCopy: actions.copy,
          ),
          gap(),
          SettingsSection(
            icon: Icons.key_rounded,
            color: primaryOrange,
            accentColor: AccentStripCard.accentAt(1),
            title: 'Credentials'.tr,
            subtitle:
                'Banij administration issues, rotates and revokes these credentials and configures your storefront with them. Contact support if one needs to change.'
                    .tr,
            child: IntegrationCredentialsView(credentials: integration.credentials, onCopy: actions.copy),
          ),
          gap(),
          SettingsSection(
            icon: Icons.webhook_rounded,
            color: infoBlue,
            accentColor: AccentStripCard.accentAt(1),
            title: 'Webhook'.tr,
            subtitle:
                'Where the ERP tells your storefront that products, prices or stock changed. One HTTPS address per website; every delivery is signed.'
                    .tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IntegrationWebhookView(webhook: integration.webhook, onCopy: actions.copy),
                UIHelper.verticalSpace(10.h),
                Text(
                  'Banij administration sets this address and its signing secret and configures your storefront with them. Contact support if it needs to change.'
                      .tr,
                  style: TextStyle(fontSize: 11.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
                ),
              ],
            ),
          ),
          gap(),
          SettingsSection(
            icon: Icons.sync_problem_rounded,
            color: integration.failures.isEmpty ? successGreen : errorRed,
            accentColor: integration.failures.isEmpty ? AccentStripCard.neutralOf(context) : errorRed,
            title: integration.failures.isEmpty
                ? 'Failed synchronisation'.tr
                : '${'Failed synchronisation'.tr} (${integration.failures.length})',
            subtitle: 'Deliveries that ran out of automatic retries. Retrying sends the same event again, with the same identifier.'.tr,
            child: IntegrationFailuresView(
              failures: integration.failures,
              isBusy: controller.isBusy,
              onRetry: actions.retry,
            ),
          ),
          gap(),
          SettingsSection(
            icon: Icons.outbox_rounded,
            color: const Color(0xFF8B5CF6),
            accentColor: AccentStripCard.neutralOf(context),
            title: 'Recent deliveries'.tr,
            subtitle: 'What was sent to your storefront, newest first.'.tr,
            child: IntegrationDeliveriesView(deliveries: integration.deliveries),
          ),
          gap(),
          SettingsSection(
            icon: Icons.swap_vert_rounded,
            color: const Color(0xFF0EA5E9),
            accentColor: AccentStripCard.neutralOf(context),
            title: 'Recent calls'.tr,
            subtitle: 'The last calls your storefront made, as they were answered. Quote the request identifier when you contact support.'.tr,
            child: IntegrationCallsView(calls: integration.recentCalls, onCopy: actions.copy),
          ),
        ],
      ),
    );
  }
}
