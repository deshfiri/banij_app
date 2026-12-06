import 'package:flutter/widgets.dart';

import '../../../../providers/notification_provider.dart';
import '../../../notification/model/notification_category.dart';

/// The notification screen's display filters (All / Unread and one
/// category). The list itself comes from [notifications], which this loads
/// when the screen opens.
class NotificationFiltersController extends ChangeNotifier {
  /// The signed-in account's notifications, shared app-wide (the dashboard
  /// bell reads its unread count).
  final NotificationProvider notifications;

  bool showUnreadOnly = false;

  /// Null shows every category.
  NotificationCategory? category;
  bool _disposed = false;

  NotificationFiltersController({required this.notifications});

  /// Loads the list once the first frame is drawn: the shared provider
  /// notifies the screens behind this one, which must not happen mid-build.
  void loadAfterFirstFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifications.fetchNotifications();
    });
  }

  void setShowUnreadOnly(bool value) {
    showUnreadOnly = value;
    _notify();
  }

  void setCategory(NotificationCategory? value) {
    category = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
