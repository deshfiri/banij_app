import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/notification_provider.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../customers/presentation/widgets/customer_placeholder.dart';
import 'controllers/content_library_controller.dart';
import 'widgets/content_filter_sheet.dart';
import 'widgets/content_list_header.dart';
import 'widgets/content_product_card.dart';
import 'widgets/content_type_bar.dart';

/// The marketing content available for the partner's products: how many
/// videos, posters, images, texts and links each has. Searchable by name or
/// BPC, with a content type, a sort and a filter sheet.
class ContentLibraryScreen extends StatelessWidget {
  const ContentLibraryScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContentLibraryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ContentLibraryController(),
      child: const _ContentLibraryView(),
    );
  }
}

/// The page: the header, the search row, the content types and the products.
class _ContentLibraryView extends StatelessWidget {
  const _ContentLibraryView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ContentLibraryController>();
    final unreadCount = context.select<NotificationProvider, int>((p) => p.unreadCount);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Content Library'.tr,
              subtitle: 'Find and download available marketing content for your products.'.tr,
              badge: c.newCount == 0
                  ? null
                  : HeroCountPill(label: '@count new'.trParams({'count': '${c.newCount}'})),
              onBack: () => Navigator.pop(context),
              trailing: HeroIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'notifications'.tr,
                badgeCount: unreadCount,
                onTap: () => Navigator.pushNamed(context, Routes.notificationScreen),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  Expanded(
                    child: HeroSearchField(
                      controller: c.searchController,
                      hintText: 'Product name or BPC'.tr,
                      onChanged: c.setSearch,
                    ),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  HeroSquareButton(
                    icon: Icons.tune_rounded,
                    isActive: c.hasSheetFilters,
                    onTap: () => ContentFilterSheet.show(context),
                  ),
                ],
              ),
            ),
            UIHelper.verticalSpace(12.h),
            ContentTypeBar(selected: c.type, onSelected: c.setType),
            const Expanded(child: _ProductsList()),
          ],
        ),
      ),
    );
  }
}

/// The matching products under their count and the sort menu, or a message
/// when there are none, with pull to refresh.
class _ProductsList extends StatelessWidget {
  const _ProductsList();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ContentLibraryController>();
    final products = c.products;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: c.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 28.h),
        itemCount: products.isEmpty ? 1 : products.length + 1,
        separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
        itemBuilder: (_, i) {
          if (products.isEmpty) return _empty(c);
          if (i == 0) {
            return ContentListHeader(count: products.length, sort: c.sort, onSortSelected: c.setSort);
          }
          final product = products[i - 1];
          return ContentProductCard(
            key: ValueKey(product.id),
            product: product,
            selectedType: c.type,
            accentColor: AccentStripCard.accentAt(i - 1),
            onTap: () => ToastUtil.showInfoMessage('Content details are coming soon'.tr),
          );
        },
      ),
    );
  }

  Widget _empty(ContentLibraryController c) => c.isFiltered
      ? CustomerPlaceholder(
          icon: Icons.search_off_rounded,
          title: 'No content found'.tr,
          message: 'Try another name, content type or filter.'.tr,
          actionLabel: 'Clear filters'.tr,
          actionIcon: Icons.filter_alt_off_rounded,
          onAction: c.clearFilters,
        )
      : CustomerPlaceholder(
          icon: Icons.perm_media_outlined,
          title: 'No content yet'.tr,
          message: 'Marketing content for your products will appear here.'.tr,
        );
}
