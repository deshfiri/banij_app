import 'package:flutter/foundation.dart';

import '../../model/website_coupon_model.dart';

/// The two lists of the coupons screen, in tab order.
enum CouponTab { active, expired }

/// State of the coupons screen: the selected tab. The coupons themselves are
/// in `CouponProvider`.
class WebsiteCouponsController extends ChangeNotifier {
  CouponTab _tab = CouponTab.active;
  CouponTab get tab => _tab;

  void selectTab(CouponTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// Selects the tab [coupon] is in.
  void showTabOf(WebsiteCouponModel coupon) =>
      selectTab(coupon.isExpiredAt(DateTime.now()) ? CouponTab.expired : CouponTab.active);
}
