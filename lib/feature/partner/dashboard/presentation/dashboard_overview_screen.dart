import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../providers/dashboard_provider.dart';
import '../../finance/presentation/invoices_receipts_screen.dart';
import 'orders_screen.dart';
import 'widgets/dashboard_home/dashboard_order_stages_section.dart';
import 'widgets/dashboard_home/dashboard_spend_section.dart';
import 'widgets/dashboard_overview/overview_sales_section.dart';
import 'widgets/dashboard_overview/overview_stat_tiles.dart';

/// Everything behind the home tab's "Spending overview" card, from
/// `/dashboard`: the headline spending figures, the monthly chart and
/// breakdown, sales and profit, and orders by stage. Opening it reloads
/// the dashboard; so does pulling down.
class DashboardOverviewScreen extends StatelessWidget {
  const DashboardOverviewScreen({super.key});

  static Future<void> open(BuildContext context) {
    context.read<DashboardProvider>().fetchDashboard();
    return Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardOverviewScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final spend = provider.spendSummary;
    final orders = provider.orderStages;
    final overview = provider.overview;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(title: 'dash_overview_title'.tr, subtitle: 'dash_overview_subtitle'.tr),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: provider.fetchDashboard,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(top: 6.h, bottom: 24.h),
                  children: [
                    OverviewStatTiles(summary: spend),
                    DashboardSpendSection(
                      summary: spend,
                      onReceipts: () => InvoicesReceiptsScreen.open(context, initialTab: 'Receipts'),
                    ),
                    if (overview != null) OverviewSalesSection(overview: overview),
                    if (orders != null)
                      DashboardOrderStagesSection(
                        orders: orders,
                        onOrders: () => OrdersScreen.open(context, 'hub_all_orders'.tr),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
