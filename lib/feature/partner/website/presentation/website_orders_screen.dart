import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../data/partner_website_api.dart';
import 'controllers/website_orders_controller.dart';
import 'website_order_detail_screen.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_orders/website_order_card.dart';
import 'widgets/website_orders/website_order_status_chips.dart';
import 'widgets/website_orders/website_orders_empty.dart';
import 'widgets/website_orders/website_orders_footer.dart';

/// Orders customers placed on a website's storefront (step 7 of the partner
/// websites guide): newest first, searchable by reference or customer, and
/// filtered by the statuses the API offers. Tapping one opens its detail.
class WebsiteOrdersScreen extends StatelessWidget {
  final String websiteId;
  final String? websiteName;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const WebsiteOrdersScreen({super.key, required this.websiteId, this.websiteName, this.api});

  static Future<void> open(
    BuildContext context, {
    required String websiteId,
    String? websiteName,
    PartnerWebsiteApi? api,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebsiteOrdersScreen(websiteId: websiteId, websiteName: websiteName, api: api),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteOrdersController(websiteId, api: api)..refresh(),
      child: _OrdersView(websiteName: websiteName),
    );
  }
}

/// The page: the header, the search box, the status chips and the orders.
class _OrdersView extends StatelessWidget {
  final String? websiteName;

  const _OrdersView({this.websiteName});

  Future<void> _open(BuildContext context, String orderId) {
    final controller = context.read<WebsiteOrdersController>();
    return WebsiteOrderDetailScreen.open(
      context,
      websiteId: controller.websiteId,
      orderId: orderId,
      api: controller.api,
      onChanged: controller.replace,
    );
  }

  String _subtitle(WebsiteOrdersController c) {
    final name = c.websiteName ?? websiteName;
    final count = c.total == null ? null : '${c.total} ${(c.total == 1 ? 'order' : 'orders').tr}';
    return [?name, ?count].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteOrdersController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            // Same header size as the other website screens; search sits
            // below it with the status chips.
            HeroPageHeader(title: 'Website orders'.tr, subtitle: _subtitle(c)),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
              child: HeroSearchField(
                controller: c.searchController,
                hintText: 'Search by order number or customer'.tr,
                onChanged: c.onSearchChanged,
                onSubmitted: c.submitSearch,
                onCleared: c.clearSearch,
              ),
            ),
            WebsiteOrderStatusChips(
              statuses: c.statuses,
              status: c.status,
              hasLoaded: c.hasLoaded,
              onStatusSelected: c.setStatus,
            ),
            Expanded(child: _OrdersList(onOpen: (orderId) => _open(context, orderId))),
          ],
        ),
      ),
    );
  }
}

/// The orders with pull to refresh: a spinner on the first load, the error
/// or empty message in their place, else the cards and a footer. Stateful
/// only to own the list's [ScrollController], which loads the next page
/// when the list nears its end.
class _OrdersList extends StatefulWidget {
  final ValueChanged<String> onOpen;

  const _OrdersList({required this.onOpen});

  @override
  State<_OrdersList> createState() => _OrdersListState();
}

class _OrdersListState extends State<_OrdersList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        context.read<WebsiteOrdersController>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteOrdersController>();
    if (c.isLoading && c.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: primaryOrange));
    }
    if (c.error != null && c.orders.isEmpty) {
      return PartnerErrorView(message: c.error!, onRetry: c.refresh);
    }

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: c.refresh,
      child: c.orders.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [WebsiteOrdersEmpty(filtered: c.isFiltered, onClear: c.clearFilters)],
            )
          : ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
              itemCount: c.orders.length + 1,
              separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
              itemBuilder: (context, i) {
                if (i == c.orders.length) {
                  return WebsiteOrdersFooter(isLoadingMore: c.isLoadingMore, hasMore: c.hasMore);
                }
                final order = c.orders[i];
                return WebsiteOrderCard(order: order, onTap: () => widget.onOpen(order.id));
              },
            ),
    );
  }
}
