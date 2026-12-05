import 'package:flutter/foundation.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/website_integration_models.dart';

/// State of the storefront connection screen: the integration, loading and
/// errors, and which action is running ('sync', or a failed delivery's
/// event id). Actions return null on success or a message to show.
class WebsiteIntegrationController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  WebsiteIntegrationController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance;

  WebsiteIntegration? integration;
  bool isLoading = false;
  String? error;

  /// When the last sync was started here, to say "just now" until reload.
  DateTime? syncedAt;

  final Set<String> _busy = {};
  bool _disposed = false;

  bool isBusy(String key) => _busy.contains(key);

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      integration = await _rx.integration(websiteId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  /// Sends a failed delivery again, with the same event id; shows the
  /// integration the API returns.
  Future<String?> retry(IntegrationDelivery delivery) => _run(delivery.eventId, () async {
        integration = await _rx.retryDelivery(websiteId, delivery.eventId);
      });

  /// Pushes the catalogue and stock to the storefront now.
  Future<String?> sync() => _run('sync', () async {
        await _rx.syncStorefront(websiteId);
        syncedAt = DateTime.now();
      });

  Future<String?> _run(String key, Future<void> Function() action) async {
    if (key.isEmpty || _busy.contains(key)) return null;
    _busy.add(key);
    _notify();
    try {
      await action();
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
