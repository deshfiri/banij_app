import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../common_widget/hero_page_header.dart';
import '../../../../../common_widget/hero_shell.dart';
import '../../../../../constants/color.dart';
import '../../../../../constants/image_const.dart';
import '../../../../../helpers/all_routes.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../../networks/api_access.dart';
import '../../../../../providers/dashboard_provider.dart';
import '../../../../../providers/notification_provider.dart';
import '../../../finance/presentation/invoices_receipts_screen.dart';
import '../dashboard_overview_screen.dart';
import '../../../../shared/dashboard/model/current_user_model.dart';
import '../../model/dashboard_model.dart';
import '../../model/dashboard_spend_summary.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_hero_header.dart';
import 'dashboard_home/dashboard_attention_card.dart';
import 'dashboard_home/dashboard_coupon_poster.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_home/dashboard_balance_panel.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_home/dashboard_home_hero.dart';
import 'dashboard_home/dashboard_overview_card.dart';
import 'dashboard_home/dashboard_product_banners.dart';
import '../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../../shared/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';

/// The partner's home tab: greeting and balances, what needs attention,
/// shortcuts, a short spending and orders overview (full view one tap
/// away), the running coupon and the product banners.
///
/// Stateful only to load the account (`/auth/me`, shared with the drawer
/// and tab heroes) and the unread count once.
class DashboardHubWidget extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const DashboardHubWidget({super.key, this.onOpenDrawer});

  @override
  State<DashboardHubWidget> createState() => _DashboardHubWidgetState();
}

class _DashboardHubWidgetState extends State<DashboardHubWidget> {
  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    // Real unread count for the bell badge.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationProvider>().fetchNotifications();
    });
  }

  Future<void> _loadCurrentUser() async {
    try {
      await currentUserRxObj.fetchCurrentUser();
    } catch (error) {
      debugPrint('Dashboard current-user request failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final data = provider.dashboardModel?.data;
    final standing = data?.standing;
    final spend = provider.spendSummary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _hero(context, data, spend),
        Expanded(
          child: RefreshIndicator(
            color: primaryOrange,
            onRefresh: () async {
              final notif = context.read<NotificationProvider>();
              final dash = context.read<DashboardProvider>();
              await _loadCurrentUser();
              await notif.fetchNotifications();
              await dash.refreshAccountSetup();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: CustomBottomNavBar.contentClearance(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The hero's sheet corners curve down into this space.
                  SizedBox(height: HeroSurface.sheetRadius * heroScale(context)),
                  if (standing?.needsAttention == true)
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                      child: _attention(context, standing!),
                    ),
                  // UIHelper.verticalSpace(20.h),
                  const QuickAccessSectionWidget(),
                  DashboardOverviewCard(
                    spend: spend,
                    orders: provider.orderStages,
                    onDetails: () => DashboardOverviewScreen.open(context),
                  ),
                  const DashboardCouponPoster(),
                  const DashboardProductBanners(),
                  UIHelper.verticalSpace(20.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context, DashboardDataModel? data, DashboardSpendSummary spend) {
    final unreadCount = context.select<NotificationProvider, int>((p) => p.unreadCount);
    final greeting = data?.greeting;
    final standing = data?.standing;
    final months = spend.months;

    return StreamBuilder(
      stream: currentUserRxObj.getCurrentUserData,
      builder: (context, snapshot) {
        // Full name from the account; the greeting carries the first name
        // only, so it is the fallback.
        final account = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data?.name : null;
        final fullName = account?.trim() ?? '';
        final name = fullName.isNotEmpty ? fullName : (greeting?.name ?? '').trim();

        return DashboardHomeHero(
          greeting: GreetingPeriod.resolve(greeting?.period),
          title: name.isEmpty ? 'dashboard'.tr : name,
          statusLabel: standing?.label?.tr,
          statusTone: standing?.tone ?? standing?.status,
          unreadCount: unreadCount,
          avatarName: name,
          onMenu: widget.onOpenDrawer,
          onNotifications: () => Navigator.pushNamed(context, Routes.notificationScreen),
          onProfile: () => context.read<DashboardProvider>().setBottomNavIndex(4),
          body: DashboardBalancePanel(
            wallet: DashboardBalanceFigure(
              label: 'Wallet balance'.tr,
              value: data?.walletUsable?.formatted ?? '৳0.00',
              caption: 'dash_ready_to_spend'.tr,
              iconAsset: walletIconAsset,
              onTap: () => Navigator.pushNamed(context, Routes.walletScreen),
            ),
            paid: DashboardBalanceFigure(
              label: 'Total paid'.tr,
              value: spend.totalFormatted.isEmpty ? '৳0.00' : spend.totalFormatted,
              caption: months == null ? 'Settled payments'.tr : 'dash_last_months'.trParams({'months': '$months'}),
              iconAsset: receiptIconAsset,
              onTap: () => InvoicesReceiptsScreen.open(context, initialTab: 'Receipts'),
            ),
          ),
        );
      },
    );
  }

  /// The standing and the one thing to do about it; `renewal` is the only
  /// action screen the server sends today.
  Widget _attention(BuildContext context, StandingModel standing) {
    final action = standing.action;
    final renewal = action?.screen == 'renewal';
    final label = standing.label?.trim() ?? '';

    return DashboardAttentionCard(
      title: label.isEmpty ? 'dash_attention_title'.tr : label.tr,
      message: renewal ? 'dash_renewal_message'.tr : 'dash_attention_message'.tr,
      tone: standing.tone ?? standing.status,
      actionLabel: action?.label?.tr,
      onAction: renewal ? () => Navigator.pushNamed(context, Routes.subscriptionScreen) : null,
    );
  }
}
