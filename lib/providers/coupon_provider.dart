import 'dart:async';

import 'package:flutter/foundation.dart';

import '../feature/partner/website/model/website_coupon_model.dart';

/// The partner's coupons, shared by the dashboard poster, the coupons list
/// and the coupon form, and the clock their countdowns run on.
///
/// Holds sample coupons in memory until the coupons API is available:
/// [refresh] is where they will load, [save] and [setActive] where changes
/// will be sent.
class CouponProvider extends ChangeNotifier {
  CouponProvider({List<WebsiteCouponModel>? coupons})
      : _coupons = [...coupons ?? WebsiteCouponModel.sampleCoupons()] {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Newest first.
  List<WebsiteCouponModel> _coupons;
  late final Timer _ticker;
  final ValueNotifier<DateTime> _clock = ValueNotifier(DateTime.now());

  /// The current time, updated every second. Separate from the provider's
  /// own notifications so only the countdowns rebuild each second.
  ValueListenable<DateTime> get clock => _clock;

  /// Coupons that have not ended, switched off ones included.
  List<WebsiteCouponModel> get active => _coupons.where((c) => !c.isExpiredAt(_clock.value)).toList();

  List<WebsiteCouponModel> get expired => _coupons.where((c) => c.isExpiredAt(_clock.value)).toList();

  /// The coupon on the dashboard poster: the newest one customers can use
  /// now, or null when there is none.
  WebsiteCouponModel? get featured => _coupons.where((c) => c.isRunningAt(_clock.value)).firstOrNull;

  Future<void> refresh() async {
    _clock.value = DateTime.now();
    notifyListeners();
  }

  /// Replaces the coupon with the same id, or puts a new one first.
  void save(WebsiteCouponModel coupon) {
    final isKnown = _coupons.any((c) => c.id == coupon.id);
    _coupons = isKnown ? [for (final c in _coupons) c.id == coupon.id ? coupon : c] : [coupon, ..._coupons];
    // A coupon that starts this minute runs at once, not a tick later.
    _clock.value = DateTime.now();
    notifyListeners();
  }

  void setActive(WebsiteCouponModel coupon, bool isActive) => save(coupon.copyWith(isActive: isActive));

  /// Advances the clock, and notifies when a coupon started or ended since
  /// the last tick.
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
