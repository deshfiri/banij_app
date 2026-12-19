import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../providers/notification_provider.dart';
import '../model/notification_category.dart';
import 'controllers/notification_filters_controller.dart';
import 'widgets/notification/notification_groups.dart';
import 'widgets/notification/notification_states.dart';
import 'widgets/notification/notification_tile.dart';
import '../../../supplier/core/presentation/widgets/supplier_load_more_button.dart';

/// Notification inbox for users and suppliers: All/Unread filter, category
/// chips (Order, Payment, …), cards styled by category and grouped by day,
/// "mark all read", and "Load more" while a supplier has older pages. Pass
/// a [controller] to drive it from outside (tests); otherwise it creates one
/// and loads on open.
class NotificationScreen extends StatelessWidget {
  final NotificationFiltersController? controller;

  const NotificationScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _NotificationView(),
      );
    }
    return ChangeNotifierProvider(
      create: (context) => NotificationFiltersController(
        notifications: context.read<NotificationProvider>(),
      )..loadAfterFirstFrame(),
      child: const _NotificationView(),
    );
  }
}

class _NotificationView extends StatelessWidget {
  const _NotificationView();

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final filters = context.watch<NotificationFiltersController>();
    final notifications = notificationProvider.notifications;
    final unreadCount = notificationProvider.unreadCount;
    final categories = notificationProvider.categories;
    // A refresh can remove the selected category; fall back to "All".
    final category = categories.contains(filters.category) ? filters.category : null;
    final categoryCounts = <NotificationCategory, int>{
      for (final c in categories) c: notifications.where((n) => n.category == c).length,
    };
    final visible = notifications
        .where((n) => !filters.showUnreadOnly || !n.isRead)
        .where((n) => category == null || n.category == category)
        .toList();

    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'notifications'.tr,
            subtitle: 'notifications_subtitle'.tr,
            trailing: unreadCount > 0
                ? HeroCountPill(label: '$unreadCount ${'unread'.tr}')
                : null,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: notificationProvider.fetchNotifications,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final sidePadding = constraints.maxWidth > 760
                        ? (constraints.maxWidth - 720) / 2
                        : 16.w;
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        sidePadding,
                        20.h,
                        sidePadding,
                        28.h,
                      ),
                      children: [
                        if (notificationProvider.isLoading &&
                            notifications.isEmpty)
                          const NotificationListShimmer()
                        else if (notificationProvider.error != null &&
                            notifications.isEmpty)
                          NotificationsError(
                            message: notificationProvider.error!,
                            onRetry: notificationProvider.fetchNotifications,
                          )
                        else if (notifications.isEmpty)
                          const NotificationsEmpty()
                        else ...[
                          NotificationsSummary(
                            count: notifications.length,
                            unreadCount: unreadCount,
                            onMarkAllRead: unreadCount > 0
                                ? notificationProvider.markAllAsRead
                                : null,
                          ),
                          if (notificationProvider.error != null) ...[
                            SizedBox(height: 12.h),
                            NotificationsInlineError(
                              message: notificationProvider.error!,
                            ),
                          ],
                          SizedBox(height: 12.h),
                          NotificationFilterBar(
                            showUnreadOnly: filters.showUnreadOnly,
                            totalCount: notifications.length,
                            unreadCount: unreadCount,
                            onChanged: filters.setShowUnreadOnly,
                          ),
                          if (categories.length > 1) ...[
                            SizedBox(height: 12.h),
                            NotificationCategoryChips(
                              categories: categories,
                              counts: categoryCounts,
                              selected: category,
                              onChanged: filters.setCategory,
                            ),
                          ],
                          SizedBox(height: 16.h),
                          if (visible.isEmpty)
                            const NotificationsAllCaughtUp()
                          else
                            ...notificationGroupedTiles(
                              visible,
                              onTap: (item) => notificationProvider.markAsRead(item.id),
                            ),
                          if (notificationProvider.hasMore)
                            SupplierLoadMoreButton(
                              isLoading: notificationProvider.isLoadingMore,
                              failed: notificationProvider.loadMoreFailed,
                              onLoadMore: notificationProvider.loadMore,
                            ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
