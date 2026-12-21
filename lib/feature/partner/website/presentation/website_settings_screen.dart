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
import '../model/website_settings_models.dart';
import 'controllers/website_settings_controller.dart';
import 'website_settings_actions.dart';
import 'widgets/partner_ui.dart' show PartnerErrorView;
import 'widgets/website_settings/settings_brand_panel.dart';
import 'widgets/website_settings/settings_form_fields.dart';
import 'widgets/website_settings/settings_save_bar.dart';
import 'widgets/website_settings/settings_section.dart';
import 'widgets/website_settings/settings_store_controls.dart';

/// Storefront settings (step 4 of the partner websites guide), in section
/// cards the header chips jump to: Brand (logo and banner, instant),
/// Information, Look (theme and colours) and Contact (saved together with
/// Save settings), and Store controls (COD SMS confirmation and
/// maintenance, instant). State lives in
/// [WebsiteSettingsController]; what the buttons do in
/// [WebsiteSettingsActions].
class WebsiteSettingsScreen extends StatelessWidget {
  final String websiteId;

  /// Shown in the header while the settings load.
  final String? initialName;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  /// Image picker (the gallery by default).
  final SettingsImagePicker? pickImage;

  const WebsiteSettingsScreen({super.key, required this.websiteId, this.initialName, this.api, this.pickImage});

  static Future<void> open(BuildContext context, {required String websiteId, String? name, PartnerWebsiteApi? api}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WebsiteSettingsScreen(websiteId: websiteId, initialName: name, api: api)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteSettingsController(websiteId, api: api)..load(),
      child: _WebsiteSettingsView(initialName: initialName, pickImage: pickImage),
    );
  }
}

/// The page: the header with its section chips, the section cards in one
/// form, and the save bar. Stateful only to keep the form's key and the
/// chips' scroll targets across rebuilds.
class _WebsiteSettingsView extends StatefulWidget {
  final String? initialName;
  final SettingsImagePicker? pickImage;

  const _WebsiteSettingsView({this.initialName, this.pickImage});

  @override
  State<_WebsiteSettingsView> createState() => _WebsiteSettingsViewState();
}

class _WebsiteSettingsViewState extends State<_WebsiteSettingsView> {
  final _formKey = GlobalKey<FormState>();

  // Jump targets for the header chips.
  late final _brand = SettingsAnchor('Brand'.tr, Icons.palette_outlined);
  late final _information = SettingsAnchor('Information'.tr, Icons.storefront_outlined);
  late final _look = SettingsAnchor('Look'.tr, Icons.style_outlined);
  late final _contact = SettingsAnchor('Contact'.tr, Icons.support_agent_rounded);
  late final _controls = SettingsAnchor('Store controls'.tr, Icons.tune_rounded);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WebsiteSettingsController>();
    final page = controller.page;
    final actions = WebsiteSettingsActions(context, controller, formKey: _formKey, pickImage: widget.pickImage);

    return PopScope(
      canPop: !controller.isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await actions.confirmDiscard();
        if (leave && context.mounted) Navigator.pop(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColorsTheme.pageBackground(context),
          body: Column(
            children: [
              HeroPageHeader(
                title: 'Website settings'.tr,
                subtitle: page?.settings.name ?? widget.initialName ?? "Your shop's name, look and contact details.".tr,
                bottom: page == null
                    ? null
                    : SettingsSectionNav(anchors: [_brand, _information, _look, _contact, _controls]),
              ),
              Expanded(child: _body(context, controller, page, actions)),
            ],
          ),
          bottomNavigationBar: page == null
              ? null
              : SettingsSaveBar(
                  dirty: controller.isDirty,
                  saving: controller.isBusy('save'),
                  onSave: actions.save,
                  onDiscard: controller.discardChanges,
                ),
        ),
      ),
    );
  }

  Widget get _gap => UIHelper.verticalSpace(14.h);

  Widget _body(
    BuildContext context,
    WebsiteSettingsController controller,
    WebsiteSettingsPage? page,
    WebsiteSettingsActions actions,
  ) {
    if (page == null) {
      if (controller.isLoading || controller.error == null) {
        return const Center(child: CircularProgressIndicator(color: primaryOrange));
      }
      return PartnerErrorView(message: controller.error!, onRetry: controller.load);
    }

    final settings = page.settings;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: controller.load,
      // Not a lazy list: every field stays built so the form checks them all.
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSection(
                key: _brand.key,
                accentColor: AccentStripCard.accentAt(0),
                icon: Icons.palette_outlined,
                color: primaryOrange,
                title: 'Brand'.tr,
                subtitle: 'Logo and banner, previewed with your name and colours.'.tr,
                appliesInstantly: true,
                child: SettingsBrandPanel(
                  settings: settings,
                  limits: page.imageLimits,
                  name: controller.name.text,
                  tagline: controller.tagline.text,
                  primaryColor: controller.primaryColor,
                  secondaryColor: controller.secondaryColor,
                  isBusy: (asset) => controller.isBusy(asset.path),
                  onUpload: actions.uploadImage,
                  onRemove: actions.removeImage,
                ),
              ),
              _gap,
              SettingsSection(
                key: _information.key,
                accentColor: AccentStripCard.accentAt(1),
                icon: Icons.storefront_outlined,
                color: infoBlue,
                title: 'Information'.tr,
                subtitle: 'How your shop introduces itself to customers.'.tr,
                child: const SettingsInformationFields(),
              ),
              _gap,
              SettingsSection(
                key: _look.key,
                accentColor: AccentStripCard.accentAt(2),
                icon: Icons.style_outlined,
                color: const Color(0xFF8B5CF6),
                title: 'Look'.tr,
                subtitle: 'The storefront theme and your brand colours.'.tr,
                child: SettingsLookFields(themes: page.themes),
              ),
              _gap,
              SettingsSection(
                key: _contact.key,
                accentColor: AccentStripCard.accentAt(0),
                icon: Icons.support_agent_rounded,
                color: successGreen,
                title: 'Contact'.tr,
                subtitle: 'How customers reach you, and where the banner leads.'.tr,
                child: const SettingsContactFields(),
              ),
              _gap,
              SettingsSection(
                key: _controls.key,
                accentColor: AccentStripCard.accentAt(1),
                icon: Icons.tune_rounded,
                color: const Color(0xFF0EA5E9),
                title: 'Store controls'.tr,
                subtitle: 'Checkout confirmation and availability.'.tr,
                appliesInstantly: true,
                child: SettingsStoreControls(
                  sms: page.smsVerification,
                  smsBusy: controller.isBusy('sms'),
                  onSmsChanged: actions.setSmsVerification,
                  inMaintenance: settings.inMaintenance,
                  maintenanceMessage: settings.maintenanceMessage,
                  maintenanceBusy: controller.isBusy('maintenance'),
                  onMaintenanceChanged: actions.setMaintenance,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
