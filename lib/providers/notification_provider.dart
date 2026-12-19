import 'package:flutter/material.dart';

import '../feature/supplier/notification/model/supplier_notification_model.dart';
import '../feature/shared/notification/model/notification_category.dart';
import '../feature/shared/notification/model/notification_model.dart';
import '../helpers/auth_routing.dart';
import '../helpers/error_message.dart';
import '../networks/api_access.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;

  /// A reviewer's own note (supplier notifications); null when none.
  final String? note;

  /// Human-readable time from the API ("2 hours ago").
  final String time;

  /// Parsed `created_at` in local time, used for Today/Yesterday grouping.
  /// Null when the API sends no parseable timestamp.
  final DateTime? createdAt;
  final NotificationCategory category;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.category,
    this.note,
    this.createdAt,
    this.isRead = false,
  });
}

/// The signed-in account's notifications: a user's from `GET /notifications`
/// (the latest ten), a supplier's from `GET /supplier/notifications` (20 to
/// a page, with [loadMore], and read state saved on the server).
class NotificationProvider extends ChangeNotifier {
  List<NotificationItem> _notifications = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;
  String? _error;

  /// Whose list is held: true for a supplier's, false for a user's, null
  /// before the first load. A list never outlives a change of account type.
  bool? _ownerIsSupplier;
  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;

  List<NotificationItem> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// More supplier pages to load.
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  /// The last [loadMore] failed; the button offers Retry.
  bool get loadMoreFailed => _loadMoreFailed;

  Future<void> fetchNotifications() async {
    if (_isLoading) return;
    final supplier = AuthRouting.hasSupplierSession;
    if (_ownerIsSupplier != supplier) {
      _notifications = [];
      _hasMore = false;
    }
    _ownerIsSupplier = supplier;
    final request = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _loadMoreFailed = false;
    _error = null;
    notifyListeners();

    try {
      if (supplier) {
        final page = await supplierNotificationRxObj.fetchNotifications();
        if (request != _requestId) return;
        _notifications = [for (final item in page.items) _fromSupplier(item)];
        _page = page.currentPage;
        _hasMore = page.hasMore;
      } else {
        final NotificationResponseModel res = await notificationRxObj
            .fetchNotifications();
        if (res.success == false) {
          throw Exception(res.message ?? 'Failed to load notifications');
        }

        final items = res.data ?? const <NotificationItemModel>[];
        if (request != _requestId) return;
        _notifications = [
          for (var i = 0; i < items.length; i++) _toItem(items[i], i),
        ];
        _hasMore = false;
      }
    } catch (error) {
      if (request == _requestId) _error = error.apiErrorMessage;
    } finally {
      if (request == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// The supplier's next page, added under the current list.
  Future<void> loadMore() async {
    if (_ownerIsSupplier != true || !_hasMore || _isLoading || _isLoadingMore) return;
    final request = _requestId;
    _isLoadingMore = true;
    _loadMoreFailed = false;
    notifyListeners();
    try {
      final page = await supplierNotificationRxObj.fetchNotifications(page: _page + 1);
      if (request != _requestId) return;
      final shown = {for (final n in _notifications) n.id};
      _notifications = [
        ..._notifications,
        for (final item in page.items)
          if (!shown.contains(item.id)) _fromSupplier(item),
      ];
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } catch (_) {
      if (request == _requestId) _loadMoreFailed = true;
    } finally {
      if (request == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  static NotificationItem _toItem(NotificationItemModel item, int index) {
    final title = item.title ?? 'Notification';
    final message = item.description ?? item.message ?? '';
    return NotificationItem(
      // Index fallback keeps ids unique so markAsRead hits the right item.
      id: item.id ?? 'local-$index',
      title: title,
      message: message,
      time: item.createdAtHuman ?? item.time ?? '',
      createdAt: DateTime.tryParse(item.createdAt ?? '')?.toLocal(),
      category: NotificationCategory.resolve(type: item.type, title: title, message: message),
      isRead: item.isRead ?? false,
    );
  }

  static NotificationItem _fromSupplier(SupplierNotificationModel item) {
    return NotificationItem(
      id: item.id,
      title: item.title,
      message: item.description,
      note: item.note,
      time: item.timeLabel(),
      createdAt: item.createdAt,
      category: NotificationCategory.resolve(
        type: item.event,
        title: item.title,
        message: item.description,
      ),
      isRead: item.isRead,
    );
  }

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Categories present in the current list, in [NotificationCategory] order.
  List<NotificationCategory> get categories {
    final present = _notifications.map((n) => n.category).toSet();
    return NotificationCategory.values.where(present.contains).toList();
  }

  /// Shows [id] as read at once; a supplier's is also saved on the server
  /// and shown unread again if that fails.
  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    final item = _notifications[index];
    item.isRead = true;
    notifyListeners();
    if (_ownerIsSupplier != true || id.isEmpty) return;
    try {
      await supplierNotificationRxObj.markRead(id);
    } catch (_) {
      item.isRead = false;
      notifyListeners();
    }
  }

  /// Shows every notification as read at once; a supplier's are also saved
  /// on the server and shown unread again if that fails.
  Future<void> markAllAsRead() async {
    final changed = [for (final n in _notifications) if (!n.isRead) n];
    for (var n in changed) {
      n.isRead = true;
    }
    notifyListeners();
    if (_ownerIsSupplier != true || changed.isEmpty) return;
    try {
      await supplierNotificationRxObj.markAllRead();
    } catch (_) {
      for (final n in changed) {
        n.isRead = false;
      }
      notifyListeners();
    }
  }
}
