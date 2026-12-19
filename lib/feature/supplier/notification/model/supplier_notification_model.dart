import 'package:intl/intl.dart';

/// One page of `GET /supplier/notifications` (newest first, 20 to a page).
class SupplierNotificationPage {
  final List<SupplierNotificationModel> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const SupplierNotificationPage({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  bool get hasMore => currentPage < lastPage;

  factory SupplierNotificationPage.fromJson(Map<String, dynamic> json) {
    final rows = json['data'];
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    final items = rows is List
        ? rows
              .whereType<Map>()
              .map(SupplierNotificationModel.fromJson)
              .toList(growable: false)
        : const <SupplierNotificationModel>[];
    final currentPage = _int(meta['current_page']) ?? 1;
    return SupplierNotificationPage(
      items: items,
      currentPage: currentPage,
      lastPage: _int(meta['last_page']) ?? currentPage,
      total: _int(meta['total']) ?? items.length,
    );
  }
}

/// `SupplierNotificationResource`: one notification, worded in the request
/// language.
class SupplierNotificationModel {
  /// For `POST /supplier/notifications/{id}/read`.
  final String id;

  /// What happened, e.g. `supplier.approved`.
  final String event;
  final String title;
  final String description;

  /// A reviewer's own note for the supplier; null when none was written.
  final String? note;
  final bool isRead;

  /// In local time; null when the server sent none.
  final DateTime? createdAt;

  const SupplierNotificationModel({
    required this.id,
    this.event = '',
    this.title = '',
    this.description = '',
    this.note,
    this.isRead = false,
    this.createdAt,
  });

  factory SupplierNotificationModel.fromJson(Map json) =>
      SupplierNotificationModel(
        id: json['id']?.toString() ?? '',
        event: json['event']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        note: _note(json['note']),
        isRead: json['is_read'] == true,
        createdAt: DateTime.tryParse(
          json['created_at']?.toString() ?? '',
        )?.toLocal(),
      );

  /// When it arrived: the time for today ("10:24 AM"), else the date and
  /// time ("02 Nov 2026, 10:24 AM"); empty without a timestamp.
  String timeLabel({DateTime? now}) {
    final at = createdAt;
    if (at == null) return '';
    final today = now ?? DateTime.now();
    final sameDay =
        at.year == today.year && at.month == today.month && at.day == today.day;
    return DateFormat(sameDay ? 'h:mm a' : 'dd MMM yyyy, h:mm a', 'en_US')
        .format(at);
  }

  /// The note as text: a string, or the text inside a note object.
  static String? _note(dynamic value) {
    final text = value is Map
        ? (value['text'] ?? value['body'] ?? value['note'])?.toString()
        : value is String
        ? value
        : null;
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}

int? _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
