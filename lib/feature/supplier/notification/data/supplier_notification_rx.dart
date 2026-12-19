import 'package:rxdart/rxdart.dart';

import '../../../../networks/rx_base.dart';
import '../../../../networks/rx_request.dart';
import '../model/supplier_notification_model.dart';
import 'supplier_notification_api.dart';

final class SupplierNotificationRx extends RxResponseInt<SupplierNotificationPage> {
  static final SupplierNotificationRx _singleton = SupplierNotificationRx._internal();
  final SupplierNotificationApi _api = SupplierNotificationApi.instance;

  SupplierNotificationRx._internal()
      : super(
          empty: const SupplierNotificationPage(),
          dataFetcher: BehaviorSubject<SupplierNotificationPage>(),
        );
  static SupplierNotificationRx get instance => _singleton;

  ValueStream<SupplierNotificationPage> get notificationsData => dataFetcher.stream;

  /// One page of the supplier's notifications (`GET /supplier/notifications`).
  Future<SupplierNotificationPage> fetchNotifications({int? page}) async {
    try {
      final data = await _api.fetchNotifications(page: page);
      return handleSuccessWithReturn(data);
    } catch (error) {
      return handleErrorWithReturn(error);
    }
  }

  /// Marks one notification read. Kept off the list stream.
  Future<void> markRead(String id) =>
      rxRequest('Supplier notification read request', () => _api.markRead(id));

  /// Marks every notification read. Kept off the list stream.
  Future<void> markAllRead() =>
      rxRequest('Supplier notifications read-all request', _api.markAllRead);
}
