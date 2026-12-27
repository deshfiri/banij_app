import 'website_coupon_model.dart';

class WebsiteCouponsResponseModel {
  final List<WebsiteCouponItem> data;

  const WebsiteCouponsResponseModel({required this.data});

  factory WebsiteCouponsResponseModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const WebsiteCouponsResponseModel(data: []);
    final rawList = json['data'] as List? ?? [];
    return WebsiteCouponsResponseModel(
      data: rawList.map((e) => WebsiteCouponItem.fromJson(e)).toList(),
    );
  }
}

class WebsiteCouponItem {
  final String id;
  final String code;
  final String? description;
  final String type;
  final String typeLabel;
  final CouponMoneyAmount? amountOff;
  final num? percentOff;
  final CouponMoneyAmount? minOrderAmount;
  final String appliesTo;
  final String appliesToLabel;
  final bool isActive;
  final String startsAt;
  final String expiresAt;
  final String state;
  final String stateLabel;
  final int uses;
  final int? usageLimit;
  final int? usageLimitPerCustomer;
  final CouponMoneyAmount? discountGiven;
  final List<CouponProductItem> products;

  const WebsiteCouponItem({
    required this.id,
    required this.code,
    this.description,
    required this.type,
    required this.typeLabel,
    this.amountOff,
    this.percentOff,
    this.minOrderAmount,
    required this.appliesTo,
    required this.appliesToLabel,
    required this.isActive,
    required this.startsAt,
    required this.expiresAt,
    required this.state,
    required this.stateLabel,
    required this.uses,
    this.usageLimit,
    this.usageLimitPerCustomer,
    this.discountGiven,
    this.products = const [],
  });

  factory WebsiteCouponItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const WebsiteCouponItem(
        id: '',
        code: '',
        type: 'fixed',
        typeLabel: '',
        appliesTo: '',
        appliesToLabel: '',
        isActive: true,
        startsAt: '',
        expiresAt: '',
        state: '',
        stateLabel: '',
        uses: 0,
      );
    }
    final rawProducts = json['products'] as List? ?? [];
    return WebsiteCouponItem(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      description: json['description']?.toString(),
      type: json['type']?.toString() ?? 'fixed',
      typeLabel: json['type_label']?.toString() ?? '',
      amountOff: json['amount_off'] != null ? CouponMoneyAmount.fromJson(json['amount_off']) : null,
      percentOff: num.tryParse(json['percent_off']?.toString() ?? ''),
      minOrderAmount: json['min_order_amount'] != null ? CouponMoneyAmount.fromJson(json['min_order_amount']) : null,
      appliesTo: json['applies_to']?.toString() ?? '',
      appliesToLabel: json['applies_to_label']?.toString() ?? '',
      isActive: json['is_active'] is bool ? json['is_active'] : true,
      startsAt: json['starts_at']?.toString() ?? '',
      expiresAt: json['expires_at']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      stateLabel: json['state_label']?.toString() ?? '',
      uses: num.tryParse(json['uses']?.toString() ?? '0')?.toInt() ?? 0,
      usageLimit: num.tryParse(json['usage_limit']?.toString() ?? '')?.toInt(),
      usageLimitPerCustomer: num.tryParse(json['usage_limit_per_customer']?.toString() ?? '')?.toInt(),
      discountGiven: json['discount_given'] != null ? CouponMoneyAmount.fromJson(json['discount_given']) : null,
      products: rawProducts.map((e) => CouponProductItem.fromJson(e)).toList(),
    );
  }

  WebsiteCouponModel toCouponModel() {
    final parsedStartsAt = DateTime.tryParse(startsAt) ?? DateTime.now().subtract(const Duration(days: 7));
    final parsedExpiresAt = DateTime.tryParse(expiresAt) ?? DateTime.now().add(const Duration(days: 30));
    final typeEnum = type == 'percentage' ? CouponDiscountType.percentage : CouponDiscountType.fixed;
    final parsedAmount = num.tryParse(amountOff?.amount ?? percentOff?.toString() ?? description ?? '20') ?? 20;
    final minAmt = num.tryParse(minOrderAmount?.amount ?? '0') ?? 0;
    final productNames = products.isNotEmpty ? products.map((p) => p.name).toList() : <String>[];
    final productTitle = productNames.isNotEmpty ? productNames.join(', ') : (appliesToLabel.isNotEmpty ? appliesToLabel : 'Entire cart');
    final imageAsset = products.isNotEmpty ? products.first.image : null;
    final savedAmt = num.tryParse(discountGiven?.amount ?? '0') ?? 0;

    return WebsiteCouponModel(
      id: id,
      code: code,
      discountType: typeEnum,
      amount: parsedAmount,
      minimumOrder: minAmt,
      startsAt: parsedStartsAt,
      expiresAt: parsedExpiresAt,
      usedCount: uses,
      totalLimit: usageLimit ?? 100,
      usesPerCustomer: usageLimitPerCustomer,
      totalSaved: savedAmt,
      productName: productTitle,
      imageAsset: imageAsset,
      isActive: isActive,
      selectedNames: productNames,
    );
  }
}

class CouponMoneyAmount {
  final String amount;
  final String currency;
  final String formatted;

  const CouponMoneyAmount({required this.amount, required this.currency, required this.formatted});

  factory CouponMoneyAmount.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const CouponMoneyAmount(amount: '0', currency: 'BDT', formatted: '৳0');
    return CouponMoneyAmount(
      amount: json['amount']?.toString() ?? '0',
      currency: json['currency']?.toString() ?? 'BDT',
      formatted: json['formatted']?.toString() ?? '৳0',
    );
  }
}

class CouponProductItem {
  final String id;
  final String name;
  final String sku;
  final String? image;

  const CouponProductItem({required this.id, required this.name, required this.sku, this.image});

  factory CouponProductItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const CouponProductItem(id: '', name: '', sku: '');
    return CouponProductItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      image: json['image']?.toString(),
    );
  }
}
