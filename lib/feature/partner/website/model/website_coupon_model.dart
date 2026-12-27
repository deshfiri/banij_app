import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../constants/image_const.dart';

enum CouponDiscountType {
  fixed('Fixed amount'),
  percentage('Percentage');

  final String label;

  const CouponDiscountType(this.label);
}

/// What the discount comes off.
enum CouponScope {
  entireCart('Entire cart'),
  products('Products'),
  categories('Categories'),
  brands('Brands');

  final String label;

  const CouponScope(this.label);
}

/// A partner's discount coupon. Holds plain values; the texts shown on the
/// poster, the cards and the form's summary are made from them here.
class WebsiteCouponModel {
  final String id;
  final String code;
  final CouponDiscountType discountType;

  /// Percent or taka, by [discountType].
  final num amount;
  final CouponScope scope;

  /// The product it is for, when it is for one.
  final String? productName;
  final String? imageAsset;

  /// Smallest order it works on; 0 for none.
  final num minimumOrder;
  final DateTime startsAt;
  final DateTime expiresAt;
  final int usedCount;

  /// How many times it can be used in all; null for no limit.
  final int? totalLimit;

  /// How many times one customer can use it; null for no limit.
  final int? usesPerCustomer;
  final num totalSaved;

  /// The partner's own note; customers never see it.
  final String note;
  final bool isActive;
  final List<String> selectedIds;
  final List<String> selectedNames;

  const WebsiteCouponModel({
    required this.id,
    required this.code,
    required this.discountType,
    required this.amount,
    this.scope = CouponScope.entireCart,
    this.productName,
    this.imageAsset,
    this.minimumOrder = 0,
    required this.startsAt,
    required this.expiresAt,
    this.usedCount = 0,
    this.totalLimit,
    this.usesPerCustomer,
    this.totalSaved = 0,
    this.note = '',
    this.isActive = true,
    this.selectedIds = const [],
    this.selectedNames = const [],
  });

  static String _taka(num value) => '৳${_number(value)}';

  /// 1500 → "1,500".
  static String _number(num value) => NumberFormat('#,##0.##').format(value);

  /// The discount alone: "20%", "৳150".
  String get offerValue => discountType == CouponDiscountType.percentage ? '${_number(amount)}%' : _taka(amount);

  /// "20% OFF".
  String get offerText => '$offerValue ${'OFF'.tr}';

  /// The product's name, or what it applies to: "Entire cart".
  String get title => productName ?? (selectedNames.isNotEmpty ? selectedNames.join(', ') : scope.label.tr);

  /// "Min. order ৳1,500".
  String get minOrderText => minimumOrder > 0
      ? 'Min. order @amount'.trParams({'amount': _taka(minimumOrder)})
      : 'No minimum order'.tr;

  String get totalSavedText => _taka(totalSaved);

  /// Share of [totalLimit] used, 0 to 1; 0 when there is no limit.
  double get usagePercentage {
    final limit = totalLimit ?? 0;
    return limit == 0 ? 0 : (usedCount / limit).clamp(0.0, 1.0);
  }

  bool hasStartedAt(DateTime now) => !startsAt.isAfter(now);

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);

  /// Customers can use it at [now].
  bool isRunningAt(DateTime now) => isActive && hasStartedAt(now) && !isExpiredAt(now);

  Map<String, dynamic> toCreateBody() => {
        'code': code,
        'description': note.trim().isNotEmpty ? note.trim() : null,
        'type': discountType == CouponDiscountType.percentage ? 'percentage' : 'fixed',
        'value': amount.toString(),
        'min_order_amount': minimumOrder > 0 ? minimumOrder.toString() : null,
        'max_discount_amount': null,
        'applies_to': scope == CouponScope.entireCart
            ? 'all'
            : (scope == CouponScope.products
                ? 'products'
                : (scope == CouponScope.categories ? 'categories' : 'brands')),
        'include_subcategories': true,
        'eligible_quantity': 1,
        'usage_limit': totalLimit,
        'usage_limit_per_customer': usesPerCustomer,
        'is_active': isActive,
        'starts_at': startsAt.toIso8601String(),
        'expires_at': expiresAt.toIso8601String(),
        'products': scope == CouponScope.products ? selectedIds : const [],
        'categories': scope == CouponScope.categories ? selectedIds : const [],
        'brands': scope == CouponScope.brands ? selectedIds : const [],
      };

  WebsiteCouponModel copyWith({bool? isActive}) => WebsiteCouponModel(
        id: id,
        code: code,
        discountType: discountType,
        amount: amount,
        scope: scope,
        productName: productName,
        imageAsset: imageAsset,
        minimumOrder: minimumOrder,
        startsAt: startsAt,
        expiresAt: expiresAt,
        usedCount: usedCount,
        totalLimit: totalLimit,
        usesPerCustomer: usesPerCustomer,
        totalSaved: totalSaved,
        note: note,
        isActive: isActive ?? this.isActive,
        selectedIds: selectedIds,
        selectedNames: selectedNames,
      );

  static List<WebsiteCouponModel> sampleCoupons() {
    final now = DateTime.now();
    final startsAt = now.subtract(const Duration(days: 7));
    return [
      WebsiteCouponModel(
        id: '1',
        code: 'WELCOME20',
        discountType: CouponDiscountType.percentage,
        amount: 20,
        scope: CouponScope.products,
        productName: 'L-S60 Mini Tactical LED',
        imageAsset: products3dIllustration,
        minimumOrder: 1500,
        startsAt: startsAt,
        expiresAt: now.add(const Duration(days: 2, hours: 14, minutes: 34, seconds: 11)),
        usedCount: 42,
        totalLimit: 100,
        totalSaved: 4200,
      ),
      WebsiteCouponModel(
        id: '2',
        code: 'SAVE150',
        discountType: CouponDiscountType.fixed,
        amount: 150,
        scope: CouponScope.products,
        productName: 'Double Spring Tummy Trimmer',
        imageAsset: myProducts3dIllustration,
        minimumOrder: 1000,
        startsAt: startsAt,
        expiresAt: now.add(const Duration(days: 5, hours: 8, minutes: 12, seconds: 44)),
        usedCount: 18,
        totalLimit: 50,
        usesPerCustomer: 1,
        totalSaved: 2700,
      ),
      WebsiteCouponModel(
        id: '3',
        code: 'WEEKEND15',
        discountType: CouponDiscountType.percentage,
        amount: 15,
        scope: CouponScope.products,
        productName: 'V&G Hair Straightener Professional',
        imageAsset: productsImage,
        minimumOrder: 800,
        startsAt: startsAt,
        expiresAt: now.add(const Duration(hours: 4, minutes: 22, seconds: 9)),
        usedCount: 65,
        totalLimit: 200,
        totalSaved: 9750,
      ),
      WebsiteCouponModel(
        id: '4',
        code: 'BANIJNEW',
        discountType: CouponDiscountType.fixed,
        amount: 50,
        scope: CouponScope.products,
        productName: 'Smart Bluetooth Speaker Portable',
        imageAsset: giftBoxImage,
        minimumOrder: 300,
        startsAt: startsAt,
        expiresAt: now.add(const Duration(days: 12, hours: 10, minutes: 15)),
        usedCount: 10,
        totalLimit: 100,
        totalSaved: 500,
      ),
    ];
  }
}
