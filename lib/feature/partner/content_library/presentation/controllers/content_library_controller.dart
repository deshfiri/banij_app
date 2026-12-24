import 'package:flutter/widgets.dart';

import '../../data/content_library_rx.dart';
import '../../model/content_product_model.dart';

enum ContentSort {
  latest('Latest release'),
  oldest('Oldest release'),
  mostContent('Most content'),
  name('Product name');

  final String label;

  const ContentSort(this.label);
}

/// How recent a product's latest release must be.
enum ContentRelease {
  anyTime('Any time', null),
  week('Last 7 days', 7),
  month('Last 30 days', 30);

  final String label;

  /// Null for no limit.
  final int? days;

  const ContentRelease(this.label, this.days);
}

/// State of the content library: its products, the search, the content type,
/// the sort and the filters. Loads from the content API (`GET /content-library`),
/// falling back to sample products if offline or loading.
class ContentLibraryController extends ChangeNotifier {
  ContentLibraryController({List<ContentProductModel>? products})
      : _products = products ?? ContentProductModel.sampleProducts() {
    refresh();
  }

  List<ContentProductModel> _products;
  final TextEditingController searchController = TextEditingController();

  String _search = '';
  ContentType? _type;
  ContentSort _sort = ContentSort.latest;
  ContentRelease _release = ContentRelease.anyTime;
  bool _onlyNew = false;
  bool _isLoading = false;

  ContentType? get type => _type;
  ContentSort get sort => _sort;
  ContentRelease get release => _release;
  bool get onlyNew => _onlyNew;
  bool get isLoading => _isLoading;

  bool get hasSheetFilters => _release != ContentRelease.anyTime || _onlyNew;
  bool get isFiltered => _search.isNotEmpty || _type != null || hasSheetFilters;

  int get newCount => _products.fold(0, (sum, product) => sum + product.newCount);

  List<ContentProductModel> get products {
    final days = _release.days;
    final since = days == null ? null : DateTime.now().subtract(Duration(days: days));
    final query = _search.toLowerCase();

    return _products.where((product) {
      if (_type != null && product.countOf(_type!) == 0) return false;
      if (_onlyNew && product.newCount == 0) return false;
      if (since != null && product.latestReleaseAt.isBefore(since)) return false;
      return product.name.toLowerCase().contains(query) || product.bpc.toLowerCase().contains(query);
    }).toList()
      ..sort(_compare);
  }

  int _compare(ContentProductModel a, ContentProductModel b) => switch (_sort) {
        ContentSort.latest => b.latestReleaseAt.compareTo(a.latestReleaseAt),
        ContentSort.oldest => a.latestReleaseAt.compareTo(b.latestReleaseAt),
        ContentSort.mostContent => _shownCount(b).compareTo(_shownCount(a)),
        ContentSort.name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };

  int _shownCount(ContentProductModel product) => _type == null ? product.total : product.countOf(_type!);

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await contentLibraryRxObj.fetchContentLibrary();
      if (res.data.isNotEmpty) {
        _products = res.data.map((item) => item.toProductModel()).toList();
      }
    } catch (_) {
      // Keep sample products as fallback
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String value) {
    _search = value.trim();
    notifyListeners();
  }

  void setType(ContentType? value) {
    _type = value;
    notifyListeners();
  }

  void setSort(ContentSort value) {
    _sort = value;
    notifyListeners();
  }

  void setRelease(ContentRelease value) {
    _release = value;
    notifyListeners();
  }

  void setOnlyNew(bool value) {
    _onlyNew = value;
    notifyListeners();
  }

  void resetSheetFilters() {
    _release = ContentRelease.anyTime;
    _onlyNew = false;
    notifyListeners();
  }

  void clearFilters() {
    searchController.clear();
    _search = '';
    _type = null;
    resetSheetFilters();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
