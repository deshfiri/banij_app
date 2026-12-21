import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../website/presentation/widgets/partner_ui.dart';
import '../../website/presentation/widgets/website_orders/website_orders_footer.dart';
import '../data/customer_api.dart';
import '../model/customer_models.dart';
import 'controllers/customers_controller.dart';
import 'customer_detail_screen.dart';
import 'widgets/customer_list/customer_card.dart';
import 'widgets/customer_list/customer_filter_bar.dart';
import 'widgets/customer_placeholder.dart';

/// The partner's customers: the people who bought from their storefronts
/// and connected stores, store by store, most recent order first.
/// Searchable by name, phone or email and filtered by audience, source and
/// store. Tapping one opens their details. Pass a [controller] to drive it
/// from outside (tests); otherwise it creates one and loads on open.
class CustomersScreen extends StatelessWidget {
  final CustomersController? controller;

  /// The API to use (the app's by default).
  final CustomerApi? api;

  const CustomersScreen({super.key, this.controller, this.api});

  static Future<void> open(BuildContext context, {CustomerApi? api}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CustomersScreen(api: api)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _CustomersView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => CustomersController(api: api)..refresh(),
      child: const _CustomersView(),
    );
  }
}

/// The page: the header, the search box, the filters and the customers.
class _CustomersView extends StatelessWidget {
  const _CustomersView();

  Future<void> _open(BuildContext context, CustomerSummary customer) =>
      CustomerDetailScreen.open(
        context,
        customer: customer,
        api: context.read<CustomersController>().api,
      );

  static String _subtitle(CustomersController c) {
    final total = c.total;
    if (total == null) return 'customers_subtitle'.tr;
    return total == 1
        ? 'customers_count_one'.tr
        : 'customers_count'.trParams({'count': '$total'});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomersController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(title: 'hub_customers'.tr, subtitle: _subtitle(c)),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
              child: HeroSearchField(
                controller: c.searchController,
                hintText: 'customers_search_hint'.tr,
                onChanged: c.onSearchChanged,
                onSubmitted: c.submitSearch,
                onCleared: c.clearSearch,
              ),
            ),
            CustomerFilterBar(
              audience: c.audience,
              source: c.source,
              stores: c.stores,
              store: c.store,
              storeLabel: c.storeLabel,
              onAudienceSelected: c.setAudience,
              onSourceToggled: c.toggleSource,
              onStoreSelected: c.setStore,
            ),
            Expanded(
              child: _CustomersList(
                onOpen: (customer) => _open(context, customer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The customers with pull to refresh: a spinner on the first load, the
/// error or empty message in their place, else the cards and a footer.
/// Stateful only to own the list's [ScrollController], which loads the
/// next page when the list nears its end.
class _CustomersList extends StatefulWidget {
  final ValueChanged<CustomerSummary> onOpen;

  const _CustomersList({required this.onOpen});

  @override
  State<_CustomersList> createState() => _CustomersListState();
}

class _CustomersListState extends State<_CustomersList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        context.read<CustomersController>().loadMore();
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
    final c = context.watch<CustomersController>();
    if (c.isLoading && c.customers.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primaryOrange),
      );
    }
    if (c.error != null && c.customers.isEmpty) {
      return PartnerErrorView(message: c.error!, onRetry: c.refresh);
    }

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: c.refresh,
      child: c.customers.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                c.isFiltered
                    ? CustomerPlaceholder(
                        icon: Icons.person_search_outlined,
                        title: 'customers_no_match_title'.tr,
                        message: 'customers_no_match_body'.tr,
                        actionLabel: 'Clear filters'.tr,
                        actionIcon: Icons.filter_alt_off_rounded,
                        onAction: c.clearFilters,
                      )
                    : CustomerPlaceholder(
                        icon: Icons.groups_outlined,
                        title: 'customers_empty_title'.tr,
                        message: 'customers_empty_body'.tr,
                      ),
              ],
            )
          : ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
              itemCount: c.customers.length + 1,
              separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
              itemBuilder: (context, i) {
                if (i == c.customers.length) {
                  return WebsiteOrdersFooter(
                    isLoadingMore: c.isLoadingMore,
                    hasMore: c.hasMore,
                  );
                }
                final customer = c.customers[i];
                return CustomerCard(
                  customer: customer,
                  accentColor: AccentStripCard.accentAt(i),
                  onTap: () => widget.onOpen(customer),
                );
              },
            ),
    );
  }
}
