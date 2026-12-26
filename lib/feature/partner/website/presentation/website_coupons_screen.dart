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


Future<void> _openForm(BuildContext context, {WebsiteCouponModel? coupon}) async {
  final saved = await NewCouponScreen.open(context, coupon: coupon);
  if (saved != null && context.mounted) context.read<WebsiteCouponsController>().showTabOf(saved);
}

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

  Future<void> _deleteCoupon(BuildContext context, CouponProvider provider, WebsiteCouponModel coupon) async {
    final deleted = await provider.delete(coupon);
    if (deleted && context.mounted) {
      _showDeleteSuccessDialog(context, coupon.code);
    }
  }

  void _showDeleteSuccessDialog(BuildContext context, String code) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: AlertDialog(
          backgroundColor: AppColorsTheme.cardBg(ctx),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: successGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle_rounded, color: successGreen, size: 38.sp),
              ),
              UIHelper.verticalSpace(14.h),
              Text(
                'Coupon Deleted'.tr,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(ctx),
                ),
              ),
              UIHelper.verticalSpace(6.h),
              Text(
                'Coupon @code deleted.'.trParams({'code': code}),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColorsTheme.textMutedColor(ctx),
                ),
              ),
              UIHelper.verticalSpace(18.h),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  minimumSize: Size(120.w, 40.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                ),
                child: Text('OK'.tr, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CouponProvider>();
    final tab = context.select<WebsiteCouponsController, CouponTab>((c) => c.tab);
    final isExpired = tab == CouponTab.expired;
    final coupons = isExpired ? provider.expired : provider.active;

    if (provider.isLoading && coupons.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: primaryOrange));
    }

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
            onDelete: () => _deleteCoupon(context, provider, coupon),
            onActiveChanged: (value) => _setActive(provider, coupon, value),
          );
        },
      ),
    );
  }
}
