import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/circular_add_button.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/coupon_provider.dart';
import '../../../../providers/notification_provider.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../model/website_coupon_model.dart';
import 'controllers/website_coupons_controller.dart';
import 'new_coupon_screen.dart';
import 'widgets/website_coupons/website_coupon_card.dart';
import 'widgets/website_coupons/website_coupons_empty.dart';
import 'widgets/website_coupons/website_coupons_tab_bar.dart';

/// The partner's discount coupons, split into active and expired: what each
/// gives, its time left and usage, and an on/off switch. The + button
/// creates a new one. The coupons come from [CouponProvider].
class WebsiteCouponsScreen extends StatelessWidget {
  const WebsiteCouponsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WebsiteCouponsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteCouponsController(),
      child: const _CouponsView(),
    );
  }
}

/// Opens the form for a new coupon, or to edit [coupon], then shows the tab
/// the saved coupon is in.
Future<void> _openForm(BuildContext context, {WebsiteCouponModel? coupon}) async {
  final saved = await NewCouponScreen.open(context, coupon: coupon);
  if (saved != null && context.mounted) context.read<WebsiteCouponsController>().showTabOf(saved);
}

/// The page: the header, the tabs and the selected tab's coupons.
class _CouponsView extends StatelessWidget {
  const _CouponsView();

  @override
  Widget build(BuildContext context) {
    final tab = context.select<WebsiteCouponsController, CouponTab>((c) => c.tab);
    final unreadCount = context.select<NotificationProvider, int>((p) => p.unreadCount);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        floatingActionButton: CircularAddButton(
          tooltip: 'New coupon'.tr,
          onPressed: () => _openForm(context),
        ),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Coupons'.tr,
              subtitle: 'Create, manage & track discount offers'.tr,
              onBack: () => Navigator.pop(context),
              trailing: HeroIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'notifications'.tr,
                badgeCount: unreadCount,
                onTap: () => Navigator.pushNamed(context, Routes.notificationScreen),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            WebsiteCouponsTabBar(
              selected: tab,
              onSelected: context.read<WebsiteCouponsController>().selectTab,
            ),
            UIHelper.verticalSpace(4.h),
            const Expanded(child: _CouponsList()),
          ],
        ),
      ),
    );
  }
}

/// The selected tab's coupons under their count, or its empty message, with
/// pull to refresh.
class _CouponsList extends StatelessWidget {
  const _CouponsList();

  String _countLabel(int count, {required bool isExpired}) {
    if (count == 1) return (isExpired ? '1 expired coupon' : '1 active coupon').tr;
    return (isExpired ? '@count expired coupons' : '@count active coupons').trParams({'count': '$count'});
  }

  void _setActive(CouponProvider provider, WebsiteCouponModel coupon, bool isActive) {
    provider.setActive(coupon, isActive);
    ToastUtil.showSuccessMessage(
      (isActive ? 'Coupon @code activated' : 'Coupon @code deactivated').trParams({'code': coupon.code}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CouponProvider>();
    final tab = context.select<WebsiteCouponsController, CouponTab>((c) => c.tab);
    final isExpired = tab == CouponTab.expired;
    final coupons = isExpired ? provider.expired : provider.active;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: provider.refresh,
      child: ListView.separated(
        // Each tab starts at its own top.
        key: ValueKey(tab),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, CircularAddButton.scrollClearance),
        itemCount: coupons.isEmpty ? 1 : coupons.length + 1,
        separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
        itemBuilder: (_, i) {
          if (coupons.isEmpty) return WebsiteCouponsEmpty(tab: tab);
          if (i == 0) {
            return DashboardSectionHeader(
              title: _countLabel(coupons.length, isExpired: isExpired),
            );
          }
          final coupon = coupons[i - 1];
          return WebsiteCouponCard(
            key: ValueKey(coupon.id),
            coupon: coupon,
            clock: provider.clock,
            isExpired: isExpired,
            accentColor: AccentStripCard.accentAt(i - 1),
            onEdit: () => _openForm(context, coupon: coupon),
            onActiveChanged: (value) => _setActive(provider, coupon, value),
          );
        },
      ),
    );
  }
}
