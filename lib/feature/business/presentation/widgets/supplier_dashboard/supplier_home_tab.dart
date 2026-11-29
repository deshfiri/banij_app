import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../constants/color.dart';
import '../../../../../constants/image_const.dart';
import '../../../../../helpers/all_routes.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../../providers/notification_provider.dart';
import '../../../../dashboard/presentation/all_modules_screen.dart';
import '../../../../dashboard/presentation/widgets/dashboard_hero_header.dart';
import '../../../../dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../application_status_card_widget.dart';

/// Supplier dashboard home (index 0): logo header, metrics, application
/// status and quick shortcuts matching the exact User Dashboard layout.
class SupplierHomeTab extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenAccount;

  const SupplierHomeTab({super.key, required this.onOpenDrawer, required this.onOpenAccount});

  @override
  State<SupplierHomeTab> createState() => _SupplierHomeTabState();
}

class _SupplierHomeTabState extends State<SupplierHomeTab> {
  @override
  void initState() {
    super.initState();
    // Real unread count for the bell badge.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationProvider>().fetchNotifications();
    });
  }

  Widget _buildIntegratedHeroHeader(BuildContext context) {
    final unreadCount = context.select<NotificationProvider, int>((p) => p.unreadCount);
    return DashboardHeroHeader(
      greeting: GreetingPeriod.resolve(null),
      title: 'supplier_dashboard'.tr,
      statusLabel: 'active'.tr,
      statusTone: 'success',
      unreadCount: unreadCount,
      avatarName: '',
      onMenu: widget.onOpenDrawer,
      onNotifications: () => Navigator.pushNamed(context, Routes.notificationScreen),
      onProfile: widget.onOpenAccount,
      metrics: [
        DashboardHeroMetric(
          title: 'total_earnings'.tr,
          value: '৳0.00',
          iconAsset: walletIconAsset,
          onTap: () => Navigator.pushNamed(context, Routes.walletScreen),
        ),
        DashboardHeroMetric(
          title: 'active_orders'.tr,
          value: '0',
          icon: Icons.inventory_2_rounded,
          onTap: () => Navigator.pushNamed(context, Routes.verificationHistoryScreen),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIntegratedHeroHeader(context),
          UIHelper.verticalSpace(16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(child: SupplierMetricCard(metric: SupplierMetric.verification)),
                    _MetricGap(),
                    Expanded(child: SupplierMetricCard(metric: SupplierMetric.requisitions)),
                  ],
                ),
                UIHelper.verticalSpace(22.h),
                ApplicationStatusCardWidget(
                  onOpenApplication: () => Navigator.pushNamed(context, Routes.kycVerificationScreen),
                ),
                UIHelper.verticalSpace(24.h),
                DashboardSectionHeader(
                  title: 'Quick Access'.tr,
                  actionLabel: 'See All'.tr,
                  onAction: () => AllModulesScreen.open(context),
                ),
                UIHelper.verticalSpace(12.h),
                QuickAccessGrid(
                  tiles: [
                    QuickAccessTile(
                      title: 'KYC Verification',
                      iconAsset: verificationIconAsset,
                      onTap: () => Navigator.pushNamed(context, Routes.kycVerificationScreen),
                    ),
                    QuickAccessTile(
                      title: 'History',
                      iconAsset: addressesIconAsset,
                      onTap: () => Navigator.pushNamed(context, Routes.verificationHistoryScreen),
                    ),
                    QuickAccessTile(
                      title: 'Account',
                      iconAsset: subscriptionIconAsset,
                      onTap: widget.onOpenAccount,
                    ),
                  ],
                ),
                UIHelper.verticalSpace(100.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGap extends StatelessWidget {
  const _MetricGap();

  @override
  Widget build(BuildContext context) => UIHelper.horizontalSpace(12.w);
}

/// The four supplier summary metrics.
enum SupplierMetric {
  verification('Verification', 'Pending', Icons.verified_user_outlined, infoBlue),
  requisitions('Requisitions', '0 Active', Icons.receipt_long_outlined, successGreen);

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const SupplierMetric(this.title, this.value, this.icon, this.color);
}

/// Card with a tinted icon box, a bold value and a muted title.
class SupplierMetricCard extends StatelessWidget {
  final SupplierMetric metric;

  const SupplierMetricCard({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: isDark ? AppColorsTheme.cardBg(context) : const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.22),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: metric.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(metric.icon, color: metric.color, size: 20.sp),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  metric.value,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  metric.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
