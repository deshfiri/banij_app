import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../constants/color.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart' show FilterOption;
import 'controllers/website_orders_controller.dart';
import 'website_order_detail_screen.dart';
import 'widgets/partner_ui.dart';
import 'widgets/website_orders/website_order_card.dart';

/// Orders customers placed on a website's storefront (step 7 of the partner
/// websites guide): newest first, searchable by reference or customer, and
/// filtered by the statuses the API offers. Tapping one opens its detail.
class WebsiteOrdersScreen extends StatelessWidget {
  final String websiteId;
  final String? websiteName;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const WebsiteOrdersScreen({super.key, required this.websiteId, this.websiteName, this.api});

  static Future<void> open(BuildContext context, {required String websiteId, String? websiteName, PartnerWebsiteApi? api}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WebsiteOrdersScreen(websiteId: websiteId, websiteName: websiteName, api: api)),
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

class _OrdersView extends StatefulWidget {
  final String? websiteName;

  const _OrdersView({this.websiteName});

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;

  WebsiteOrdersController get _controller => context.read<WebsiteOrdersController>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _controller.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _controller.setSearch(value));
  }

  void _clearFilters() {
    _debounce?.cancel();
    _search.clear();
    _controller.clearFilters();
  }

  Future<void> _open(String orderId) => WebsiteOrderDetailScreen.open(
        context,
        websiteId: _controller.websiteId,
        orderId: orderId,
        api: _controller.api,
        onChanged: _controller.replace,
      );

  String _subtitle(WebsiteOrdersController c) {
    final name = c.websiteName ?? widget.websiteName;
    final count = c.total == null ? null : '${c.total} ${(c.total == 1 ? 'order' : 'orders').tr}';
    return [?name, ?count].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteOrdersController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            // Same header size as the other website screens; search sits
            // below it with the status chips.
            HeroPageHeader(title: 'Website orders'.tr, subtitle: _subtitle(c)),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
              child: HeroSearchField(
                controller: _search,
                hintText: 'Search by order number or customer'.tr,
                onChanged: _onSearch,
                onSubmitted: (value) {
                  _debounce?.cancel();
                  _controller.setSearch(value);
                },
                onCleared: () {
                  _debounce?.cancel();
                  _controller.setSearch('');
                },
              ),
            ),
            _StatusChips(controller: c),
            Expanded(child: _list(c)),
          ],
        ),
      ),
    );
  }

  Widget _list(WebsiteOrdersController c) {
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
              children: [_Empty(filtered: c.isFiltered, onClear: _clearFilters)],
            )
          : ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
              itemCount: c.orders.length + 1,
              separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
              itemBuilder: (context, i) {
                if (i == c.orders.length) return _Footer(controller: c);
                final order = c.orders[i];
                return WebsiteOrderCard(order: order, onTap: () => _open(order.id));
              },
            ),
    );
  }
}

/// "All" plus the statuses the API offers, as a sideways row.
class _StatusChips extends StatelessWidget {
  final WebsiteOrdersController controller;

  const _StatusChips({required this.controller});

  @override
  Widget build(BuildContext context) {
    final options = [FilterOption('', 'All'.tr), ...controller.statuses];
    if (controller.statuses.isEmpty && !controller.hasLoaded) return UIHelper.verticalSpace(12.h);

    return SizedBox(
      height: 54.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
        itemCount: options.length,
        separatorBuilder: (_, _) => UIHelper.horizontalSpace(8.w),
        itemBuilder: (context, i) {
          final option = options[i];
          final value = option.value.isEmpty ? null : option.value;
          final selected = controller.status == value;
          return ChoiceChip(
            label: Text(option.label),
            selected: selected,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            selectedColor: primaryOrange,
            backgroundColor: AppColorsTheme.cardBg(context),
            side: BorderSide(color: selected ? primaryOrange : AppColorsTheme.borderColor(context)),
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColorsTheme.textMainColor(context),
            ),
            onSelected: (_) => controller.setStatus(value),
          );
        },
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final WebsiteOrdersController controller;

  const _Footer({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const Center(child: CircularProgressIndicator(color: primaryOrange, strokeWidth: 2.5)),
      );
    }
    if (controller.hasMore) return UIHelper.verticalSpace(40.h);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Center(
        child: Text(
          'You have reached the end of the list.'.tr,
          style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context)),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final bool filtered;
  final VoidCallback onClear;

  const _Empty({required this.filtered, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(32.w, 60.h, 32.w, 24.h),
      child: Column(
        children: [
          Container(
            width: 76.w,
            height: 76.w,
            decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(
              filtered ? Icons.search_off_rounded : Icons.receipt_long_rounded,
              size: 34.sp,
              color: primaryOrange,
            ),
          ),
          UIHelper.verticalSpace(16.h),
          Text(
            (filtered ? 'No orders match' : 'No orders yet').tr,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
          ),
          UIHelper.verticalSpace(6.h),
          Text(
            (filtered
                    ? 'Try another order number or customer name, or clear the filters.'
                    : 'Orders customers place on your storefront appear here.')
                .tr,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: muted),
          ),
          if (filtered) ...[
            UIHelper.verticalSpace(14.h),
            PartnerActionButton(label: 'Clear filters'.tr, icon: Icons.filter_alt_off_rounded, onPressed: onClear),
          ],
        ],
      ),
    );
  }
}
