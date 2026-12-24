import 'content_product_model.dart';

class ContentLibraryResponseModel {
  final List<ContentLibraryItem> data;
  final bool facilityAllowed;

  const ContentLibraryResponseModel({
    required this.data,
    required this.facilityAllowed,
  });

  factory ContentLibraryResponseModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ContentLibraryResponseModel(data: [], facilityAllowed: true);
    }
    final rawList = json['data'] as List? ?? [];
    return ContentLibraryResponseModel(
      data: rawList.map((e) => ContentLibraryItem.fromJson(e)).toList(),
      facilityAllowed: json['facility_allowed'] ?? true,
    );
  }
}

class ContentLibraryItem {
  final String slug;
  final String name;
  final String sku;
  final String category;
  final ContentImage? image;
  final LatestRelease? latestRelease;
  final int releasesCount;

  const ContentLibraryItem({
    required this.slug,
    required this.name,
    required this.sku,
    required this.category,
    this.image,
    this.latestRelease,
    required this.releasesCount,
  });

  factory ContentLibraryItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ContentLibraryItem(
        slug: '',
        name: '',
        sku: '',
        category: '',
        releasesCount: 0,
      );
    }
    return ContentLibraryItem(
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      category: json['category'] ?? '',
      image: json['image'] != null ? ContentImage.fromJson(json['image']) : null,
      latestRelease: json['latest_release'] != null ? LatestRelease.fromJson(json['latest_release']) : null,
      releasesCount: json['releases_count'] ?? 0,
    );
  }

  ContentProductModel toProductModel() {
    DateTime parsedDate = DateTime.now();
    if (latestRelease?.publishedAt != null) {
      parsedDate = DateTime.tryParse(latestRelease!.publishedAt!) ?? DateTime.now();
    }
    return ContentProductModel(
      id: slug.isNotEmpty ? slug : sku,
      name: name,
      bpc: sku,
      image: image?.url,
      counts: {ContentType.video: releasesCount > 0 ? releasesCount : 1},
      newCount: releasesCount > 0 ? 1 : 0,
      latestReleaseAt: parsedDate,
    );
  }
}

class ContentImage {
  final String? url;
  final String? alt;

  const ContentImage({this.url, this.alt});

  factory ContentImage.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const ContentImage();
    return ContentImage(
      url: json['url'],
      alt: json['alt'],
    );
  }
}

class LatestRelease {
  final String? title;
  final String? publishedAt;

  const LatestRelease({this.title, this.publishedAt});

  factory LatestRelease.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const LatestRelease();
    return LatestRelease(
      title: json['title'],
      publishedAt: json['published_at'],
    );
  }
}
