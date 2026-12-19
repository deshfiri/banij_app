import 'my_product_model.dart';

/// Answer of `PUT /my-products/{product}/websites/{website}`: whether the
/// product is now on sale on that storefront, and at what price.
class MyProductWebsiteResult {
  final String website;
  final bool published;

  /// The selling price on that storefront (server-formatted), when set.
  final PriceModel? price;

  const MyProductWebsiteResult({required this.website, required this.published, this.price});

  /// [website] and [published] (what was asked) fill in a sparse answer.
  factory MyProductWebsiteResult.fromJson(Map<String, dynamic> json, {required String website, required bool published}) {
    final rawPrice = json['price'];
    final rawPublished = json['published'];
    return MyProductWebsiteResult(
      website: json['website']?.toString() ?? website,
      published: rawPublished is bool ? rawPublished : published,
      price: rawPrice is Map<String, dynamic> ? PriceModel.fromJson(rawPrice) : null,
    );
  }
}

/// Where a bought product is on sale, from `ownership.storefronts` on
/// `GET /my-products`. Entries are matched to the account's websites by id,
/// then host, then name; an entry with `published: false` is not on sale.
abstract final class MyProductStorefronts {
  static bool isOnSale(List<Map<String, dynamic>> storefronts, {required String id, String? host, String? name}) {
    for (final entry in storefronts) {
      if (!_matches(entry, id: id, host: host, name: name)) continue;
      final published = entry['published'] ?? entry['is_published'];
      return published is bool ? published : true;
    }
    return false;
  }

  static bool _matches(Map<String, dynamic> entry, {required String id, String? host, String? name}) {
    String? text(Object? value) {
      if (value is Map) value = value['id'] ?? value['public_id'];
      final t = value?.toString().trim().toLowerCase();
      return t == null || t.isEmpty ? null : t;
    }

    final ids = {text(entry['website']), text(entry['website_id']), text(entry['id'])}..remove(null);
    if (ids.contains(id.toLowerCase())) return true;
    final entryHost = text(entry['host'] ?? entry['domain'] ?? entry['url']);
    if (host != null && entryHost != null && entryHost.contains(host.toLowerCase())) return true;
    final entryName = text(entry['name'] ?? entry['title']);
    return ids.isEmpty && entryHost == null && name != null && entryName == name.trim().toLowerCase();
  }
}
