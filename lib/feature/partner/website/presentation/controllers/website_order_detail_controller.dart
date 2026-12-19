import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/website_order_models.dart';

/// State of one website order: the order, loading/errors, and which action
/// is running ('cancel', 'return', or a return's id). Actions return null
/// on success or a message to show.
class WebsiteOrderDetailController extends ChangeNotifier {
  final String websiteId;
  final String orderId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  /// Called with the order's new list row after a cancel or a return, so
  /// the list shows it without reloading.
  final ValueChanged<WebsiteOrderSummary>? onChanged;

  WebsiteOrderDetailController(
    this.websiteId,
    this.orderId, {
    PartnerWebsiteApi? api,
    String Function()? newKey,
    this.onChanged,
  })  : api = api ?? PartnerWebsiteApi.instance,
        _newKey = newKey ?? (() => const Uuid().v4());

  WebsiteOrderDetail? order;
  bool isLoading = false;
  String? error;

  /// Something changed here, so the list should show the new state.
  bool hasChanges = false;

  final String Function() _newKey;
  String? _returnKey;
  final Set<String> _busy = {};
  bool _disposed = false;

  bool isBusy(String key) => _busy.contains(key);

  /// The key for the return being asked for: made once per attempt and
  /// kept until it succeeds, so a retry after a dropped connection is the
  /// same request (the API answers `200` with the same return).
  String get returnKey => _returnKey ??= _newKey();

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      order = await _rx.order(websiteId, orderId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  /// Cancels the (unpaid) order; shows the order it returns.
  Future<String?> cancel() => _run('cancel', () async {
        order = await _rx.cancelOrder(websiteId, orderId);
      });

  /// Asks for a return, then reloads the order (the response carries the
  /// return only). A new attempt gets a new key once this one succeeds.
  Future<String?> requestReturn(ReturnRequestInput input) => _run('return', () async {
        await _rx.requestReturn(websiteId, orderId, input);
        _returnKey = null;
        order = await _rx.order(websiteId, orderId);
      });

  /// Withdraws a return before the goods come back.
  Future<String?> cancelReturn(OrderReturn ret) => _run(ret.id, () async {
        order = await _rx.cancelReturn(websiteId, orderId, ret.id);
      });

  Future<String?> _run(String key, Future<void> Function() action) async {
    if (order == null || _busy.contains(key)) return null;
    _busy.add(key);
    _notify();
    try {
      await action();
      hasChanges = true;
      if (order case final updated?) onChanged?.call(updated.summary);
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _busy.remove(key);
      _notify();
    }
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
