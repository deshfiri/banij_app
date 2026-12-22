import '../../../../constants/image_const.dart';

class WebsiteCouponModel {
  final String id;
  final String code;
  final String discountText; // e.g. "20% OFF", "৳150 OFF"
  final String productTitle;
  final String? imageAsset;
  final String minOrderText; // e.g. "Min. order ৳500"
  final String validUntilText; // e.g. "Valid until Jan 31, 2026"
  final DateTime expiresAt;
  final int usedCount;
  final int totalLimit;
  final String totalSaved; // e.g. "৳4,200"
  final bool isExpired;
  bool isActive;

  WebsiteCouponModel({
    required this.id,
    required this.code,
    required this.discountText,
    required this.productTitle,
    this.imageAsset,
    required this.minOrderText,
    required this.validUntilText,
    required this.expiresAt,
    required this.usedCount,
    required this.totalLimit,
    required this.totalSaved,
    this.isExpired = false,
    this.isActive = true,
  });

  double get usagePercentage => (usedCount / totalLimit).clamp(0.0, 1.0);
  int get usagePercentageInt => (usagePercentage * 100).round();

  static List<WebsiteCouponModel> sampleCoupons() {
    return [
      WebsiteCouponModel(
        id: '1',
        code: 'WELCOME20',
        discountText: '20% OFF',
        productTitle: 'L-S60 Mini Tactical LED Flashlight',
        imageAsset: products3dIllustration,
        minOrderText: 'Min. order ৳500',
        validUntilText: 'Valid until Jan 31, 2026',
        expiresAt: DateTime.now().add(const Duration(days: 2, hours: 14, minutes: 35, seconds: 12)),
        usedCount: 42,
        totalLimit: 100,
        totalSaved: '৳4,200',
        isActive: true,
      ),
      WebsiteCouponModel(
        id: '2',
        code: 'SAVE150',
        discountText: '৳150 OFF',
        productTitle: 'Double Spring Tummy Trimmer',
        imageAsset: myProducts3dIllustration,
        minOrderText: 'Min. order ৳1,000 · First order only',
        validUntilText: 'Valid until Feb 15, 2026',
        expiresAt: DateTime.now().add(const Duration(days: 5, hours: 8, minutes: 12, seconds: 44)),
        usedCount: 18,
        totalLimit: 50,
        totalSaved: '৳2,700',
        isActive: true,
      ),
      WebsiteCouponModel(
        id: '3',
        code: 'WEEKEND15',
        discountText: '15% OFF',
        productTitle: 'V&G Hair Straightener Professional',
        imageAsset: productsImage,
        minOrderText: 'Min. order ৳800',
        validUntilText: 'Valid until Dec 31, 2026',
        expiresAt: DateTime.now().add(const Duration(hours: 4, minutes: 22, seconds: 9)),
        usedCount: 65,
        totalLimit: 200,
        totalSaved: '৳9,750',
        isActive: true,
      ),
      WebsiteCouponModel(
        id: '4',
        code: 'BANIJNEW',
        discountText: '৳50 OFF',
        productTitle: 'Smart Bluetooth Speaker Portable',
        imageAsset: giftBoxImage,
        minOrderText: 'Min. order ৳300',
        validUntilText: 'Valid until Mar 01, 2026',
        expiresAt: DateTime.now().add(const Duration(days: 12, hours: 10, minutes: 15)),
        usedCount: 10,
        totalLimit: 100,
        totalSaved: '৳500',
        isActive: true,
      ),
    ];
  }
}
