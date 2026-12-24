class ContentDetailResponseModel {
  final ContentDetailData? data;

  const ContentDetailResponseModel({this.data});

  factory ContentDetailResponseModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const ContentDetailResponseModel();
    return ContentDetailResponseModel(
      data: json['data'] != null ? ContentDetailData.fromJson(json['data']) : null,
    );
  }
}

class ContentDetailData {
  final ContentProductDetail? product;
  final List<ContentReleaseItem> releases;

  const ContentDetailData({this.product, this.releases = const []});

  factory ContentDetailData.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const ContentDetailData();
    final rawReleases = json['releases'] as List? ?? [];
    return ContentDetailData(
      product: json['product'] != null ? ContentProductDetail.fromJson(json['product']) : null,
      releases: rawReleases.map((e) => ContentReleaseItem.fromJson(e)).toList(),
    );
  }
}

class ContentProductDetail {
  final String slug;
  final String name;
  final String sku;
  final String category;
  final ContentDetailImage? image;

  const ContentProductDetail({
    required this.slug,
    required this.name,
    required this.sku,
    required this.category,
    this.image,
  });

  factory ContentProductDetail.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ContentProductDetail(slug: '', name: '', sku: '', category: '');
    }
    return ContentProductDetail(
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      category: json['category'] ?? '',
      image: json['image'] != null ? ContentDetailImage.fromJson(json['image']) : null,
    );
  }
}

class ContentDetailImage {
  final String? url;
  final String? alt;

  const ContentDetailImage({this.url, this.alt});

  factory ContentDetailImage.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const ContentDetailImage();
    return ContentDetailImage(
      url: json['url'],
      alt: json['alt'],
    );
  }
}

class ContentReleaseItem {
  final String id;
  final String title;
  final String publishedAt;
  final List<ContentBlockItem> blocks;

  const ContentReleaseItem({
    required this.id,
    required this.title,
    required this.publishedAt,
    this.blocks = const [],
  });

  factory ContentReleaseItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ContentReleaseItem(id: '', title: '', publishedAt: '');
    }
    final rawBlocks = json['blocks'] as List? ?? [];
    return ContentReleaseItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      publishedAt: json['published_at'] ?? '',
      blocks: rawBlocks.map((e) => ContentBlockItem.fromJson(e)).toList(),
    );
  }
}

class ContentBlockItem {
  final String type;
  final String url;
  final String label;
  final String? description;

  const ContentBlockItem({
    required this.type,
    required this.url,
    required this.label,
    this.description,
  });

  factory ContentBlockItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ContentBlockItem(type: 'link', url: '', label: '');
    }
    return ContentBlockItem(
      type: json['type'] ?? 'link',
      url: json['url'] ?? '',
      label: json['label'] ?? json['url'] ?? '',
      description: json['description'],
    );
  }
}
