import 'package:flutter/foundation.dart';

import '../../../../../helpers/error_message.dart';
import '../../../../../networks/api_access.dart';
import '../../data/product_api.dart';
import '../../model/my_product_model.dart';
import '../../model/my_product_website_model.dart';
import '../widgets/website/website_card.dart';

typedef LoadAccountWebsites = Future<List<WebsiteListItem>> Function();
typedef SetProductOnWebsite = Future<MyProductWebsiteResult> Function(
  String product,
  String website, {
  required bool published,
  String? price,
});

/// "Add to my website" for a product this account bought: its websites
/// (`GET /websites`), whether the product is on sale on each, and putting it
/// on or taking it off (`PUT /my-products/{product}/websites/{website}`).
/// Actions return null on success or a message to show.
class MyProductWebsitesController extends ChangeNotifier {
  final ProductItemModel product;
  final LoadAccountWebsites _loadWebsites;
  final SetProductOnWebsite _setOnWebsite;

  MyProductWebsitesController(this.product, {LoadAccountWebsites? loadWebsites, SetProductOnWebsite? setOnWebsite})
      : _loadWebsites = loadWebsites ?? _accountWebsites,
        _setOnWebsite = setOnWebsite ?? MyProductApi.instance.setOnWebsite;

  static Future<List<WebsiteListItem>> _accountWebsites() async =>
      WebsiteListItem.fromResponse(await websiteRxObj.fetchWebsites());

  static final RegExp _money = RegExp(r'^\d{1,9}(\.\d{1,2})?$');

  List<WebsiteListItem> _websites = const [];
  bool isLoading = false;
  String? error;
  final Map<String, bool> _published = {};
  final Map<String, String> _prices = {};
  final Set<String> _busy = {};
  bool _disposed = false;

  /// The account's websites that exist (a package slot without a website
  /// cannot sell anything yet).
  List<WebsiteListItem> get websites => _websites;

  bool isBusy(String websiteId) => _busy.contains(websiteId);

  /// On sale on [website]: what changed here, else `ownership.storefronts`.
  bool isOnSale(WebsiteListItem website) {
    final id = website.id;
    if (id == null) return false;
    return _published[id] ??
        MyProductStorefronts.isOnSale(
          product.ownershipDetails?.storefronts ?? const [],
          id: id,
          host: website.host,
          name: website.name,
        );
  }

  /// The selling price set here on [websiteId] (server-formatted), if any.
  String? priceOn(String websiteId) => _prices[websiteId];

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      final all = await _loadWebsites();
      _websites = all.where((w) => w.id != null && w.id!.isNotEmpty).toList();
    } catch (e) {
      final message = e.apiErrorMessage;
      error = message.isEmpty ? 'Could not load your websites.' : message;
    } finally {
      isLoading = false;
      _notify();
    }
  }

  /// Puts the product on sale on [website], at [price] when given (else the
  /// server's default).
  Future<String?> putOnSale(WebsiteListItem website, {String? price}) {
    if (website.awaitingApproval) {
      return Future.value('Admin has not approved your website yet. You can manage it once it is approved.');
    }
    final priceError = validatePrice(price ?? '');
    if (priceError != null) return Future.value(priceError);
    return _set(website, published: true, price: price);
  }

  /// Takes the product off sale on [website] (its selection and price stay).
  Future<String?> takeOffSale(WebsiteListItem website) => _set(website, published: false);

  Future<String?> _set(WebsiteListItem website, {required bool published, String? price}) async {
    final id = website.id;
    final slug = product.slug;
    if (id == null || slug == null || slug.isEmpty || _busy.contains(id)) return null;
    _busy.add(id);
    _notify();
    try {
      final result = await _setOnWebsite(slug, id, published: published, price: price);
      _published[id] = result.published;
      final shown = result.price?.formatted ?? result.price?.amount;
      if (shown != null && shown.isNotEmpty) _prices[id] = shown;
      return null;
    } catch (e) {
      final message = e.apiErrorMessage;
      return message.isEmpty ? 'Something went wrong. Please try again.' : message;
    } finally {
      _busy.remove(id);
      _notify();
    }
  }

  /// Empty (the server's default price) or an exact decimal like 1250 or
  /// 1250.50. Whether it is inside the allowed range is the server's check.
  static String? validatePrice(String raw) {
    final text = raw.trim();
    if (text.isEmpty || _money.hasMatch(text)) return null;
    return 'Enter a price like 1250 or 1250.50.';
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
