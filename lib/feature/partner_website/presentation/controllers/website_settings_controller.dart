import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/website_settings_models.dart';

/// State of the website settings screen: the loaded settings, the form
/// draft (text fields, theme and colours), unsaved changes, `422` field
/// errors, and which write is running ('save', 'logo', 'banner', 'sms',
/// 'maintenance'). Actions return null on success or a message to show.
class WebsiteSettingsController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  WebsiteSettingsController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance {
    for (final field in _textFields) {
      field.addListener(_notify);
    }
  }

  WebsiteSettingsPage? page;
  bool isLoading = false;
  String? error;

  /// Something was saved here, so the screen that opened this one should
  /// reload the website.
  bool hasSavedChanges = false;

  /// `422 errors.<field>` from the last save, keyed by the API field name.
  Map<String, String> fieldErrors = const {};

  final Set<String> _busy = {};
  bool _disposed = false;

  // ── Form draft ────────────────────────────────────────────────────────

  final name = TextEditingController();
  final tagline = TextEditingController();
  final about = TextEditingController();
  final contactEmail = TextEditingController();
  final contactPhone = TextEditingController();
  final contactAddress = TextEditingController();
  final bannerLink = TextEditingController();

  String theme = 'classic';
  String primaryColor = WebsiteColors.defaultPrimary;
  String secondaryColor = WebsiteColors.defaultSecondary;

  /// What the form held after the last load or save.
  WebsiteSettingsInput? _saved;

  List<TextEditingController> get _textFields =>
      [name, tagline, about, contactEmail, contactPhone, contactAddress, bannerLink];

  WebsiteSettingsInput get draft => WebsiteSettingsInput(
        name: name.text,
        tagline: tagline.text,
        about: about.text,
        theme: theme,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        contactEmail: contactEmail.text,
        contactPhone: contactPhone.text,
        contactAddress: contactAddress.text,
        bannerLinkUrl: bannerLink.text,
      );

  bool get isDirty => _saved != null && draft != _saved;

  bool isBusy(String key) => _busy.contains(key);

  void setTheme(String value) {
    if (value == theme) return;
    theme = value;
    _clear('theme');
  }

  void setPrimaryColor(String hex) {
    primaryColor = WebsiteColors.normalise(hex) ?? primaryColor;
    _clear('primary_color');
  }

  void setSecondaryColor(String hex) {
    secondaryColor = WebsiteColors.normalise(hex) ?? secondaryColor;
    _clear('secondary_color');
  }

  /// The server's message for [field] from the last save, if any.
  String? fieldError(String field) => fieldErrors[field];

  /// Called when the person edits a field the server complained about.
  void clearFieldError(String field) => _clear(field);

  /// Puts back what was last saved.
  void discardChanges() {
    final settings = page?.settings;
    if (settings != null) _fill(settings);
  }

  // ── Loading ───────────────────────────────────────────────────────────

  /// Loads the settings. The form is filled only when it has no unsaved
  /// changes, so a pull-to-refresh never wipes what the person typed.
  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      final loaded = await _rx.settings(websiteId);
      final keepDraft = isDirty;
      page = loaded;
      if (!keepDraft) _fill(loaded.settings);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  // ── Writes ────────────────────────────────────────────────────────────

  /// Saves the whole form. On `422` the field messages go to [fieldErrors].
  Future<String?> save() async {
    if (page == null || _busy.contains('save')) return null;
    fieldErrors = const {};
    return _run('save', () async {
      final saved = await _rx.saveSettings(websiteId, draft);
      page = page!.copyWith(settings: saved);
      _fill(saved);
    });
  }

  /// Checks a picked image against `image_limits`; a message, or null when
  /// it may be uploaded.
  String? checkImage({required String fileName, required int bytes}) {
    final limits = page?.imageLimits ?? const WebsiteImageLimits();
    if (!limits.acceptsFile(fileName)) {
      return 'Choose a @types image.'.trParams({'types': limits.typesLabel});
    }
    if (bytes > limits.maxBytes) {
      return 'The image must be @size or smaller.'.trParams({'size': limits.sizeLabel});
    }
    return null;
  }

  Future<String?> uploadImage(
    WebsiteImageAsset asset, {
    required String filePath,
    required String fileName,
    required int bytes,
  }) async {
    if (page == null || _busy.contains(asset.path)) return null;
    final problem = checkImage(fileName: fileName, bytes: bytes);
    if (problem != null) return problem;
    return _run(asset.path, () async {
      _apply(await _rx.uploadImage(websiteId, asset, filePath: filePath, fileName: fileName));
    });
  }

  Future<String?> removeImage(WebsiteImageAsset asset) async {
    if (page == null || _busy.contains(asset.path)) return null;
    return _run(asset.path, () async => _apply(await _rx.removeImage(websiteId, asset)));
  }

  Future<String?> setSmsVerification(bool enabled) async {
    final current = page;
    if (current == null || current.smsVerification.locked || _busy.contains('sms')) return null;
    return _run('sms', () async {
      final updated = await _rx.setSmsVerification(websiteId, enabled: enabled);
      page = page!.copyWith(settings: _merge(updated), smsVerification: current.smsVerification.withChoice(enabled));
    });
  }

  Future<String?> setMaintenance(bool enabled, {String? message}) async {
    if (page == null || _busy.contains('maintenance')) return null;
    return _run('maintenance', () async {
      _apply(await _rx.setStoreMaintenance(websiteId, enabled: enabled, message: message));
    });
  }

  // ── Plumbing ──────────────────────────────────────────────────────────

  Future<String?> _run(String key, Future<void> Function() action) async {
    _busy.add(key);
    _notify();
    try {
      await action();
      hasSavedChanges = true;
      return null;
    } on PartnerWebsiteException catch (e) {
      if (key == 'save') fieldErrors = e.fieldErrors;
      return e.message;
    } catch (e) {
      return e.toString();
    } finally {
      _busy.remove(key);
      _notify();
    }
  }

  /// Shows a write's result without touching the form draft.
  void _apply(WebsiteSettings updated) => page = page!.copyWith(settings: _merge(updated));

  /// A write response missing an id (or name) keeps the loaded ones.
  WebsiteSettings _merge(WebsiteSettings updated) {
    final current = page!.settings;
    if (updated.id.isNotEmpty && updated.name.isNotEmpty) return updated;
    return WebsiteSettings(
      id: updated.id.isEmpty ? current.id : updated.id,
      name: updated.name.isEmpty ? current.name : updated.name,
      host: updated.host.isEmpty ? current.host : updated.host,
      status: updated.status.isEmpty ? current.status : updated.status,
      tagline: updated.tagline,
      about: updated.about,
      theme: updated.theme,
      primaryColor: updated.primaryColor,
      secondaryColor: updated.secondaryColor,
      logoUrl: updated.logoUrl,
      bannerUrl: updated.bannerUrl,
      bannerLinkUrl: updated.bannerLinkUrl,
      contactEmail: updated.contactEmail,
      contactPhone: updated.contactPhone,
      contactAddress: updated.contactAddress,
      maintenanceMessage: updated.maintenanceMessage,
    );
  }

  void _fill(WebsiteSettings settings) {
    final input = settings.toInput();
    name.text = input.name;
    tagline.text = input.tagline;
    about.text = input.about;
    contactEmail.text = input.contactEmail;
    contactPhone.text = input.contactPhone;
    contactAddress.text = input.contactAddress;
    bannerLink.text = input.bannerLinkUrl;
    theme = input.theme;
    primaryColor = input.primaryColor;
    secondaryColor = input.secondaryColor;
    _saved = draft;
    fieldErrors = const {};
    _notify();
  }

  void _clear(String field) {
    if (fieldErrors.containsKey(field)) {
      fieldErrors = Map.of(fieldErrors)..remove(field);
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final field in _textFields) {
      field.dispose();
    }
    super.dispose();
  }
}
