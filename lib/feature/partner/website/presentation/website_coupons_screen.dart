import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/circular_add_button.dart';
import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/segmented_pill_tabs.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/notification_provider.dart';
import '../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../model/website_coupon_model.dart';
import 'widgets/website_coupon_card.dart';

/// Coupons Screen matching the reference screenshot A-to-Z:
/// Hero header, segmented pill tabs ([Active Coupons] vs [Expired]),
/// section header row with coupon count, coupon cards list,
/// and floating circular `+` button.
class WebsiteCouponsScreen extends StatefulWidget {
  const WebsiteCouponsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WebsiteCouponsScreen()),
    );
  }

  @override
  State<WebsiteCouponsScreen> createState() => _WebsiteCouponsScreenState();
}

class _WebsiteCouponsScreenState extends State<WebsiteCouponsScreen> {
  int _selectedTabIndex = 0; // 0: Active Coupons, 1: Expired
  final List<WebsiteCouponModel> _coupons = WebsiteCouponModel.sampleCoupons();

  List<WebsiteCouponModel> get _activeCoupons =>
      _coupons.where((c) => !c.isExpired).toList();

  List<WebsiteCouponModel> get _expiredCoupons =>
      _coupons.where((c) => c.isExpired).toList();

  void _openCreateCouponSheet() {
    ToastUtil.showSuccessMessage('Create Coupon form coming soon'.tr);
  }

  void _editCoupon(WebsiteCouponModel coupon) {
    ToastUtil.showSuccessMessage('Edit coupon ${coupon.code}'.tr);
  }

  @override
  Widget build(BuildContext context) {
    final activeList = _activeCoupons;
    final expiredList = _expiredCoupons;
    final currentList = _selectedTabIndex == 0 ? activeList : expiredList;
    final unreadCount = context.select<NotificationProvider, int>((p) => p.unreadCount);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        floatingActionButton: CircularAddButton(
          tooltip: 'New Coupon'.tr,
          onPressed: _openCreateCouponSheet,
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
            // Coupons Content with RefreshIndicator & ListView
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () async => setState(() {}),
                child: currentList.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 100.h),
                        children: [
                          SegmentedPillTabs(
                            tabs: [
                              SegmentedPillTab(label: 'Active Coupons'.tr, icon: Icons.confirmation_number_outlined),
                              SegmentedPillTab(label: 'Expired'.tr, icon: Icons.timer_off_outlined),
                            ],
                            selectedIndex: _selectedTabIndex,
                            onSelected: (index) => setState(() => _selectedTabIndex = index),
                          ),
                          UIHelper.verticalSpace(14.h),
                          DashboardSectionHeader(
                            title: _selectedTabIndex == 0
                                ? '@count active coupons'.trParams({'count': '${activeList.length}'})
                                : '@count expired coupons'.trParams({'count': '${expiredList.length}'}),
                          ),
                          UIHelper.verticalSpace(40.h),
                          EmptyStateWidget(
                            icon: Icons.confirmation_number_outlined,
                            message: _selectedTabIndex == 0
                                ? 'No active coupons'.tr
                                : 'No expired coupons'.tr,
                            subtitle: 'Tap + New Coupon to create a discount code.'.tr,
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 100.h),
                        itemCount: currentList.length + 2,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 14.h),
                              child: SegmentedPillTabs(
                                tabs: [
                                  SegmentedPillTab(label: 'Active Coupons'.tr, icon: Icons.confirmation_number_outlined),
                                  SegmentedPillTab(label: 'Expired'.tr, icon: Icons.timer_off_outlined),
                                ],
                                selectedIndex: _selectedTabIndex,
                                onSelected: (i) => setState(() => _selectedTabIndex = i),
                              ),
                            );
                          }
                          if (index == 1) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: DashboardSectionHeader(
                                title: _selectedTabIndex == 0
                                    ? '@count active coupons'.trParams({'count': '${activeList.length}'})
                                    : '@count expired coupons'.trParams({'count': '${expiredList.length}'}),
                              ),
                            );
                          }
                          final coupon = currentList[index - 2];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: WebsiteCouponCard(
                              coupon: coupon,
                              onEdit: () => _editCoupon(coupon),
                              onToggleActive: (val) {
                                ToastUtil.showSuccessMessage(
                                  val
                                      ? 'Coupon ${coupon.code} activated'.tr
                                      : 'Coupon ${coupon.code} deactivated'.tr,
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
