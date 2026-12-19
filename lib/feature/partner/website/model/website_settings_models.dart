import 'package:flutter/painting.dart';

/// Storefront settings (step 4 of the partner websites guide):
/// `GET /websites/{website}/settings` and the writes that return the website.

/// Logo or banner: the `{asset}` in `/websites/{website}/settings/{asset}`.
enum WebsiteImageAsset {
  logo('logo'),
  banner('banner');

  final String path;
  const WebsiteImageAsset(this.path);
}

/// The shop's editable profile, from `data` (a `WebsiteDetailResource`).
class WebsiteSettings {
  final String id;
  final String name;
  final String host;
  final String status;
  final String? tagline;
  final String? about;
  final String theme;
  final String primaryColor;
  final String secondaryColor;
  final String? logoUrl;
  final String? bannerUrl;
  final String? bannerLinkUrl;
  final String? contactEmail;
  final String? contactPhone;
  final String? contactAddress;
  final String? maintenanceMessage;

  const WebsiteSettings({
    required this.id,
    required this.name,
    this.host = '',
    this.status = '',
    this.tagline,
    this.about,
    this.theme = 'classic',
    this.primaryColor = WebsiteColors.defaultPrimary,
    this.secondaryColor = WebsiteColors.defaultSecondary,
    this.logoUrl,
    this.bannerUrl,
    this.bannerLinkUrl,
    this.contactEmail,
    this.contactPhone,
    this.contactAddress,
    this.maintenanceMessage,
  });

  /// From `{data: {...}}` or the resource itself.
  factory WebsiteSettings.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? _map(json['data']) : json;
    final contact = _map(data['contact']);
    final lifecycle = _map(data['lifecycle']);
    return WebsiteSettings(
      id: _text(data['id']) ?? '',
      name: _text(data['name']) ?? '',
      host: _text(data['host']) ?? _text(data['domain']) ?? '',
      status: (_text(data['status']) ?? '').toLowerCase(),
      tagline: _text(data['tagline']),
      about: _text(data['about']),
      theme: (_text(data['theme']) ?? 'classic').toLowerCase(),
      primaryColor: WebsiteColors.normalise(_text(data['primary_color'])) ?? WebsiteColors.defaultPrimary,
      secondaryColor: WebsiteColors.normalise(_text(data['secondary_color'])) ?? WebsiteColors.defaultSecondary,
      logoUrl: _text(data['logo_url']),
      bannerUrl: _text(data['banner_url']),
      bannerLinkUrl: _text(data['banner_link_url']),
      contactEmail: _text(contact['email'] ?? data['contact_email']),
      contactPhone: _text(contact['phone'] ?? data['contact_phone']),
      contactAddress: _text(contact['address'] ?? data['contact_address']),
      maintenanceMessage: _text(lifecycle['maintenance_message']),
    );
  }

  bool get inMaintenance => status == 'maintenance';

  String? imageUrl(WebsiteImageAsset asset) => switch (asset) {
        WebsiteImageAsset.logo => logoUrl,
        WebsiteImageAsset.banner => bannerUrl,
      };

  /// What the form starts from.
  WebsiteSettingsInput toInput() => WebsiteSettingsInput(
        name: name,
        tagline: tagline ?? '',
        about: about ?? '',
        theme: theme,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        contactEmail: contactEmail ?? '',
        contactPhone: contactPhone ?? '',
        contactAddress: contactAddress ?? '',
        bannerLinkUrl: bannerLinkUrl ?? '',
      );
}

/// The `PUT /websites/{website}/settings` body. Every field is sent each
/// time; empty optional text goes as null.
class WebsiteSettingsInput {
  final String name;
  final String tagline;
  final String about;
  final String theme;
  final String primaryColor;
  final String secondaryColor;
  final String contactEmail;
  final String contactPhone;
  final String contactAddress;
  final String bannerLinkUrl;

  const WebsiteSettingsInput({
    required this.name,
    this.tagline = '',
    this.about = '',
    required this.theme,
    required this.primaryColor,
    required this.secondaryColor,
    this.contactEmail = '',
    this.contactPhone = '',
    this.contactAddress = '',
    this.bannerLinkUrl = '',
  });

  Map<String, dynamic> toJson() {
    String? optional(String value) => value.trim().isEmpty ? null : value.trim();
    return {
      'name': name.trim(),
      'tagline': optional(tagline),
      'about': optional(about),
      'theme': theme,
      'primary_color': primaryColor.toLowerCase(),
      'secondary_color': secondaryColor.toLowerCase(),
      'contact_email': optional(contactEmail),
      'contact_phone': optional(contactPhone),
      'contact_address': optional(contactAddress),
      'banner_link_url': optional(bannerLinkUrl),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is WebsiteSettingsInput && _mapEquals(toJson(), other.toJson());

  @override
  int get hashCode => Object.hashAll(toJson().values);

  static bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) =>
      a.length == b.length && a.keys.every((k) => a[k] == b[k]);
}

/// A storefront theme (`themes[]`).
class WebsiteThemeOption {
  final String value;
  final String label;

  const WebsiteThemeOption(this.value, this.label);

  /// Used when the server sends none.
  static const fallback = [
    WebsiteThemeOption('classic', 'Classic'),
    WebsiteThemeOption('modern', 'Modern'),
    WebsiteThemeOption('minimal', 'Minimal'),
  ];
}

/// What a logo or banner upload may be (`image_limits`).
class WebsiteImageLimits {
  final int maxBytes;

  /// Normalised file types: `jpeg`, `png`, `webp`.
  final List<String> accepted;

  const WebsiteImageLimits({this.maxBytes = 2 * 1024 * 1024, this.accepted = const ['jpeg', 'png', 'webp']});

  factory WebsiteImageLimits.fromJson(Object? json) {
    final m = _map(json);
    final bytes = int.tryParse('${m['max_bytes'] ?? ''}');
    final types = m['accepted'] is List
        ? [for (final t in m['accepted'] as List) _normaliseType('$t')].where((t) => t.isNotEmpty).toSet().toList()
        : const <String>[];
    return WebsiteImageLimits(
      maxBytes: bytes != null && bytes > 0 ? bytes : 2 * 1024 * 1024,
      accepted: types.isEmpty ? const ['jpeg', 'png', 'webp'] : types,
    );
  }

  /// "image/jpeg", ".jpg", "JPG" → "jpeg".
  static String _normaliseType(String raw) {
    var t = raw.trim().toLowerCase();
    if (t.contains('/')) t = t.split('/').last;
    if (t.startsWith('.')) t = t.substring(1);
    return t == 'jpg' ? 'jpeg' : t;
  }

  bool acceptsFile(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0) return false;
    return accepted.contains(_normaliseType(fileName.substring(dot + 1)));
  }

  /// "JPEG, PNG or WebP".
  String get typesLabel {
    final names = [for (final t in accepted) t == 'webp' ? 'WebP' : t.toUpperCase()];
    if (names.length < 2) return names.join();
    return '${names.sublist(0, names.length - 1).join(', ')} or ${names.last}';
  }

  /// "2 MB" (or "500 KB").
  String get sizeLabel {
    const mb = 1024 * 1024;
    if (maxBytes >= mb) {
      final value = maxBytes / mb;
      return '${value == value.roundToDouble() ? value.round() : value.toStringAsFixed(1)} MB';
    }
    return '${(maxBytes / 1024).round()} KB';
  }
}

/// Cash-on-delivery SMS confirmation (`sms_verification`). When [locked],
/// the platform decides and [effective] is what customers get.
class SmsVerificationSetting {
  final bool enabled;
  final bool locked;
  final bool effective;

  const SmsVerificationSetting({this.enabled = false, this.locked = false, this.effective = false});

  factory SmsVerificationSetting.fromJson(Object? json) {
    final m = _map(json);
    final enabled = _bool(m['enabled']);
    return SmsVerificationSetting(
      enabled: enabled,
      locked: _bool(m['locked']),
      effective: m.containsKey('effective') ? _bool(m['effective']) : enabled,
    );
  }

  /// After the shop changes its choice (the write returns only the website).
  SmsVerificationSetting withChoice(bool value) =>
      SmsVerificationSetting(enabled: value, locked: locked, effective: locked ? effective : value);
}

/// Everything the settings screen shows.
class WebsiteSettingsPage {
  final WebsiteSettings settings;
  final List<WebsiteThemeOption> themes;
  final WebsiteImageLimits imageLimits;
  final SmsVerificationSetting smsVerification;

  const WebsiteSettingsPage({
    required this.settings,
    this.themes = WebsiteThemeOption.fallback,
    this.imageLimits = const WebsiteImageLimits(),
    this.smsVerification = const SmsVerificationSetting(),
  });

  factory WebsiteSettingsPage.fromJson(Map<String, dynamic> json) {
    final themes = <WebsiteThemeOption>[
      if (json['themes'] is List)
        for (final t in json['themes'] as List)
          if (t is Map && _text(t['value']) != null)
            WebsiteThemeOption(_text(t['value'])!.toLowerCase(), _text(t['label']) ?? _text(t['value'])!),
    ];
    return WebsiteSettingsPage(
      settings: WebsiteSettings.fromJson(json),
      themes: themes.isEmpty ? WebsiteThemeOption.fallback : themes,
      imageLimits: WebsiteImageLimits.fromJson(json['image_limits']),
      smsVerification: SmsVerificationSetting.fromJson(json['sms_verification']),
    );
  }

  WebsiteSettingsPage copyWith({WebsiteSettings? settings, SmsVerificationSetting? smsVerification}) =>
      WebsiteSettingsPage(
        settings: settings ?? this.settings,
        themes: themes,
        imageLimits: imageLimits,
        smsVerification: smsVerification ?? this.smsVerification,
      );
}

/// Storefront colours as the API wants them: lowercase `#rrggbb`.
abstract final class WebsiteColors {
  static const defaultPrimary = '#1f2937';
  static const defaultSecondary = '#f97316';

  static final _hex = RegExp(r'^#?([0-9a-fA-F]{6})$');

  /// "#1F2937", "1f2937" → "#1f2937"; null when not a six-digit hex.
  static String? normalise(String? value) {
    final match = _hex.firstMatch(value?.trim() ?? '');
    return match == null ? null : '#${match.group(1)!.toLowerCase()}';
  }

  static Color toColor(String hex) {
    final value = normalise(hex) ?? defaultPrimary;
    return Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }

  static String fromColor(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  /// Readable text on [background] (white or near-black).
  static Color onColor(Color background) =>
      background.computeLuminance() > 0.5 ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
}

/// Client-side checks that mirror the server's rules, so most mistakes are
/// caught before saving. Each returns a translation key or null; a key with
/// `@max` takes the limit as a parameter ([tooLong]).
abstract final class WebsiteSettingsRules {
  static const tooLong = 'Keep this under @max characters.';

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Enter the website name.';
    if (v.length < 2) return 'The name must be at least 2 characters.';
    if (v.length > 120) return 'The name may be at most 120 characters.';
    return null;
  }

  static String? maxLength(String value, int max) =>
      value.trim().length > max ? tooLong : null;

  static String? email(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;
    if (v.length > 255 || !_email.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  /// A page on the shop (starting with `/`) or an `https://` address.
  static String? bannerLink(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;
    if (v.length > 2048) return tooLong;
    if (v.startsWith('/') && !v.startsWith('//')) return null;
    final uri = Uri.tryParse(v);
    if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) return null;
    return 'Use a page on your shop (starting with /) or an https:// address.';
  }
}

Map<String, dynamic> _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : const {};

String? _text(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty || text == 'null' ? null : text;
}

bool _bool(Object? value) => switch (value) {
      bool b => b,
      num n => n != 0,
      String s => const {'1', 'true', 'yes', 'on'}.contains(s.trim().toLowerCase()),
      _ => false,
    };
