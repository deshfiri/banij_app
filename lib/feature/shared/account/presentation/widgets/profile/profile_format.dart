import 'package:get/get.dart';

import '../../../../../../common_widget/tone_badge_widget.dart';

/// Text helpers for the profile screens.

/// API tone for a status word ("active", "pending_review", "rejected"…).
String profileTone(String? raw) {
  final s = (raw ?? '').toLowerCase();
  if (RegExp('reject|suspend|block|fail|denied|expire|inactive|unverified').hasMatch(s)) return 'danger';
  if (RegExp('pending|review|submit|progress|incomplete|draft').hasMatch(s)) return 'warning';
  if (RegExp('active|approved|verified|complete|success').hasMatch(s)) return 'success';
  return 'neutral';
}

/// "pending_review" → "Pending review".
String profileHumanize(String raw) {
  final text = raw.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
  return text.isEmpty ? raw : text[0].toUpperCase() + text.substring(1);
}

/// Readable names of the platform roles on `/auth/me`.
List<String> profileRoleNames(List<dynamic>? raw) => [
  for (final role in raw ?? const [])
    if (role is Map) (role['label'] ?? role['name'] ?? role['slug'] ?? '').toString() else role.toString(),
].where((r) => r.trim().isNotEmpty).map(profileHumanize).toList();

/// `en` / `bn` → the language's name.
String? profileLanguageName(String? locale) => switch (locale?.toLowerCase()) {
  null || '' => null,
  final l when l.startsWith('bn') => 'বাংলা (Bangla)',
  final l when l.startsWith('en') => 'English',
  final l => l.toUpperCase(),
};

/// "Verified" / "Not verified" badge, or null when there is nothing to
/// verify or the state is unknown.
ToneBadge? profileVerifiedBadge(bool? verified, {required bool hasValue}) {
  if (!hasValue || verified == null) return null;
  return ToneBadge(
    label: verified ? 'prof_verified'.tr : 'prof_not_verified'.tr,
    tone: verified ? 'success' : 'warning',
  );
}

/// The first value with text, trimmed.
String? profileFirstNonEmpty(List<String?> values) {
  for (final v in values) {
    if (v != null && v.trim().isNotEmpty) return v.trim();
  }
  return null;
}
