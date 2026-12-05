import 'package:flutter/foundation.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/partner_website_models.dart';

/// State of the website detail screen: the website, loading/errors, and
/// which action is running (by charge/domain/hosting id, or 'sync' /
/// 'maintenance'). Actions return null on success or a message to show.
class WebsiteDetailController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  WebsiteDetailController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance;

  WebsiteDetail? detail;
  bool isLoading = false;
  String? error;
  final Set<String> _busy = {};
  bool _disposed = false;

  bool isBusy(String key) => _busy.contains(key);

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      detail = await _rx.detail(websiteId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<String?> payCharge(WebsiteCharge charge) => _run(charge.id, (d) => _rx.payCharge(d, charge.id));

  Future<String?> renewDomain(WebsiteDomain domain) => _run(domain.id, (d) => _rx.renewDomain(d, domain.id));

  Future<String?> renewHosting(WebsiteHosting hosting) => _run(hosting.id, (d) => _rx.renewHosting(d, hosting.id));

  Future<String?> sync() => _run('sync', _rx.sync);

  Future<String?> setMaintenance(bool enabled, {String? message}) =>
      _run('maintenance', (d) => _rx.setMaintenance(d, enabled: enabled, message: message));

  /// Runs a write that returns the website and shows it straight away (no
  /// refetch, as the guide recommends).
  Future<String?> _run(String key, Future<WebsiteDetail> Function(WebsiteDetail current) action) async {
    final current = detail;
    if (current == null || _busy.contains(key)) return null;
    _busy.add(key);
    _notify();
    try {
      detail = await action(current);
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
