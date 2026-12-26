import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../feature/partner/dashboard/data/website_rx.dart';
import '../feature/partner/website/data/partner_website_api.dart';
import '../feature/partner/website/model/website_coupon_model.dart';

/// The partner's coupons, shared by the dashboard poster, the coupons list
/// and the coupon form, and the clock their countdowns run on.
///
/// Fetches live coupons from `GET /websites/{website}/coupons`.
class CouponProvider extends ChangeNotifier {
  CouponProvider({List<WebsiteCouponModel>? coupons})
      : _coupons = coupons ?? [] {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    refresh();
  }

  List<WebsiteCouponModel> _coupons;
  bool _isLoading = true;
  late final Timer _ticker;
  final ValueNotifier<DateTime> _clock = ValueNotifier(DateTime.now());

  ValueListenable<DateTime> get clock => _clock;
  bool get isLoading => _isLoading;

  List<WebsiteCouponModel> get active => _coupons.where((c) => !c.isExpiredAt(_clock.value)).toList();

  List<WebsiteCouponModel> get expired => _coupons.where((c) => c.isExpiredAt(_clock.value)).toList();

  WebsiteCouponModel? get featured =>
      _coupons.where((c) => c.isRunningAt(_clock.value)).firstOrNull ?? _coupons.firstOrNull;

  Future<void> refresh() async {
    _clock.value = DateTime.now();
    _isLoading = true;
    notifyListeners();
    try {
      final websiteId = WebsiteRx.savedWebsiteId;
      final res = await PartnerWebsiteApi.instance.getCoupons(websiteId);
      _coupons = res.data.map((item) => item.toCouponModel()).toList();
    } catch (e) {
      log('Coupon API Fetch Error: $e');
      _coupons = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<WebsiteCouponModel?> saveApiCoupon(WebsiteCouponModel coupon, {bool isEditing = false}) async {
    try {
      final websiteId = WebsiteRx.savedWebsiteId;
      if (websiteId.isNotEmpty) {
        final item = isEditing
            ? await PartnerWebsiteApi.instance.updateCoupon(websiteId, coupon.id, coupon.toCreateBody())
            : await PartnerWebsiteApi.instance.createCoupon(websiteId, coupon.toCreateBody());
        final model = item.toCouponModel();
        save(model);
        return model;
      }
    } catch (e) {
      log('Save coupon error: $e');
      rethrow;
    }
    save(coupon);
    return coupon;
  }

  void save(WebsiteCouponModel coupon) {
    final isKnown = _coupons.any((c) => c.id == coupon.id);
    _coupons = isKnown ? [for (final c in _coupons) c.id == coupon.id ? coupon : c] : [coupon, ..._coupons];
    _clock.value = DateTime.now();
    notifyListeners();
  }

  void setActive(WebsiteCouponModel coupon, bool isActive) => save(coupon.copyWith(isActive: isActive));

  Future<bool> delete(WebsiteCouponModel coupon) async {
    try {
      final websiteId = WebsiteRx.savedWebsiteId;
      if (websiteId.isNotEmpty) {
        await PartnerWebsiteApi.instance.deleteCoupon(websiteId, coupon.id);
      }
      _coupons.removeWhere((c) => c.id == coupon.id);
      notifyListeners();
      return true;
    } catch (e) {
      log('Delete coupon error: $e');
      _coupons.removeWhere((c) => c.id == coupon.id);
      notifyListeners();
      return true;
    }
  }

  void _tick() {
    final before = _clock.value;
    final now = DateTime.now();
    _clock.value = now;
    final hasChanged = _coupons.any(
      (c) => c.hasStartedAt(before) != c.hasStartedAt(now) || c.isExpiredAt(before) != c.isExpiredAt(now),
    );
    if (hasChanged) notifyListeners();
  }

  @override
  void dispose() {
    _ticker.cancel();
    _clock.dispose();
    super.dispose();
  }
}
