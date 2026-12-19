import 'package:flutter/foundation.dart';

import '../../data/partner_website_api.dart';
import '../../data/partner_website_rx.dart';
import '../../model/partner_website_models.dart';

/// State of a website's categories: add, rename, show/hide, remove and
/// arrange. Actions return null on success or a message to show.
class WebsiteCategoriesController extends ChangeNotifier {
  final String websiteId;
  final PartnerWebsiteApi api;

  /// Requests go through the Rx over [api].
  late final PartnerWebsiteRx _rx = PartnerWebsiteRx.of(api);

  WebsiteCategoriesController(this.websiteId, {PartnerWebsiteApi? api}) : api = api ?? PartnerWebsiteApi.instance;

  List<WebsiteCategory> categories = const [];
  bool isLoading = false;
  bool isSaving = false;
  String? error;
  final Set<String> _busy = {};
  bool _disposed = false;

  bool isBusy(String id) => _busy.contains(id);

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      categories = await _rx.categories(websiteId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<String?> add(String name) => _save(() async {
        final created = await _rx.addCategory(websiteId, name);
        categories = [...categories, created];
      });

  Future<String?> rename(WebsiteCategory category, String name) =>
      _row(category.id, () async => _replace(await _rx.updateCategory(websiteId, category.id, name: name)));

  Future<String?> setActive(WebsiteCategory category, bool active) =>
      _row(category.id, () async => _replace(await _rx.updateCategory(websiteId, category.id, isActive: active)));

  Future<String?> remove(WebsiteCategory category) => _row(category.id, () async {
        await _rx.removeCategory(websiteId, category.id);
        categories = categories.where((c) => c.id != category.id).toList();
      });

  /// Moves the row at [oldIndex] to [newIndex] (its index after the move,
  /// as `onReorderItem` reports it) and saves the whole order. Restores the
  /// previous order if the save fails.
  Future<String?> move(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return null;
    final before = categories;
    final list = [...categories];
    list.insert(newIndex, list.removeAt(oldIndex));
    categories = list;
    _notify();
    final error = await _save(() async {
      categories = await _rx.reorderCategories(websiteId, list.map((c) => c.id).toList());
    });
    if (error != null) {
      categories = before;
      _notify();
    }
    return error;
  }

  void _replace(WebsiteCategory updated) {
    categories = [for (final c in categories) c.id == updated.id ? updated : c];
  }

  Future<String?> _row(String id, Future<void> Function() action) async {
    if (_busy.contains(id)) return null;
    _busy.add(id);
    _notify();
    try {
      await action();
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _busy.remove(id);
      _notify();
    }
  }

  Future<String?> _save(Future<void> Function() action) async {
    if (isSaving) return null;
    isSaving = true;
    _notify();
    try {
      await action();
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isSaving = false;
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
