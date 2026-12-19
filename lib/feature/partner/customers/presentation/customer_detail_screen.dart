import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../website/presentation/widgets/partner_ui.dart';
import '../data/customer_api.dart';
import '../model/customer_models.dart';
import 'controllers/customer_detail_controller.dart';
import 'widgets/customer_detail/customer_orders_section.dart';
import 'widgets/customer_detail/customer_profile_card.dart';
import 'widgets/customer_ui.dart';

/// One customer: who they are and how to reach them, their orders, total
/// spent and last order, and their orders in that store. The tapped row
/// shows at once; when the server sends no details or orders, a message
/// takes the orders' place. Pass a [controller] to drive it from outside
/// (tests); otherwise it creates one and loads on open.
class CustomerDetailScreen extends StatelessWidget {
  final CustomerSummary customer;
  final CustomerDetailController? controller;

  /// The API to use (the app's by default).
  final CustomerApi? api;

  const CustomerDetailScreen({super.key, required this.customer, this.controller, this.api});

  static Future<void> open(BuildContext context, {required CustomerSummary customer, CustomerApi? api}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CustomerDetailScreen(customer: customer, api: api)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _CustomerDetailView());
    }
    return ChangeNotifierProvider(
      create: (_) => CustomerDetailController(customer, api: api)..load(),
      child: const _CustomerDetailView(),
    );
  }
}

class _CustomerDetailView extends StatelessWidget {
  const _CustomerDetailView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomerDetailController>();
    final customer = c.customer;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'customer_details'.tr,
              subtitle: [CustomerUi.name(customer), if (customer.store.isNotEmpty) customer.store].join(' · '),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: RefreshIndicator(
                  color: primaryOrange,
                  onRefresh: c.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
                    children: [
                      CustomerProfileCard(customer: customer, address: c.address),
                      UIHelper.verticalSpace(12.h),
                      CustomerStats(customer: customer, tiles: true),
                      PartnerSectionHeader(title: 'customer_orders_in_store'.tr),
                      CustomerOrdersSection(
                        orders: c.orders,
                        isLoading: c.isLoading,
                        error: c.error,
                        notFound: c.notFound,
                        store: customer.store,
                        onRetry: c.load,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
