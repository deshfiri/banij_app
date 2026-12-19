import '../model/supplier_notification_model.dart';
import '../../core/data/supplier_api_helpers.dart';
import '../../core/data/supplier_endpoints.dart';

/// The supplier's own notifications (supplier bearer token).
final class SupplierNotificationApi {
  static final SupplierNotificationApi _singleton = SupplierNotificationApi._internal();
  SupplierNotificationApi._internal();
  static SupplierNotificationApi get instance => _singleton;

  /// `GET /supplier/notifications?page=`: newest first, 20 to a page.
  Future<SupplierNotificationPage> fetchNotifications({int? page}) async =>
      SupplierNotificationPage.fromJson(await supplierGetJson(SupplierEndPoints.notifications(page: page)));

  /// `POST /supplier/notifications/{id}/read`; `404` for one that is not
  /// this supplier's.
  Future<void> markRead(String id) async {
    await supplierPost(SupplierEndPoints.readNotification(id));
  }

  /// `POST /supplier/notifications/read`.
  Future<void> markAllRead() async {
    await supplierPost(SupplierEndPoints.readAllNotifications());
  }
}
