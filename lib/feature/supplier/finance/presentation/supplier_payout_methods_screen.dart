import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import 'controllers/supplier_payout_methods_controller.dart';
import 'widgets/supplier_payout_methods/supplier_add_method_button.dart';
import 'widgets/supplier_payout_methods/supplier_payout_method_shimmer.dart';
import 'widgets/supplier_payout_methods/supplier_payout_method_tile.dart';

/// Payout methods: where the supplier's withdrawals are paid, the default
/// one marked. Pass a [controller] to drive it from outside (tests);
/// otherwise it creates one and loads on open.
class SupplierPayoutMethodsScreen extends StatelessWidget {
  final SupplierPayoutMethodsController? controller;

  const SupplierPayoutMethodsScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierPayoutMethodsView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierPayoutMethodsController()..refresh(),
      child: const _SupplierPayoutMethodsView(),
    );
  }
}

/// The page: the header, the methods and the add button.
class _SupplierPayoutMethodsView extends StatelessWidget {
  static const String _intro =
      'Where your withdrawals are paid. Only the last four digits are ever shown again after saving.';

  const _SupplierPayoutMethodsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'Payout methods'.tr,
            subtitle: _intro.tr,
          ),
          const Expanded(child: _PayoutMethodsContent()),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: const SupplierAddMethodButton(),
    );
  }
}

/// Placeholders while loading, then the methods (or why there are none),
/// with pull to refresh.
class _PayoutMethodsContent extends StatelessWidget {
  const _PayoutMethodsContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierPayoutMethodsController>();
    final methods = controller.options.methods;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
        children: [
          if (controller.isLoading)
            for (var index = 0; index < 2; index++) ...[
              if (index > 0) UIHelper.verticalSpace(10.h),
              SupplierPayoutMethodShimmer(),
            ]
          else if (controller.error != null)
            SizedBox(
              height: 260.h,
              child: EmptyStateWidget(
                icon: Icons.error_outline_rounded,
                message: 'Could not load payout methods'.tr,
                subtitle: controller.error,
              ),
            )
          else if (methods.isEmpty)
            SizedBox(
              height: 260.h,
              child: EmptyStateWidget(
                icon: Icons.account_balance_wallet_outlined,
                message: 'No payout methods available'.tr,
              ),
            )
          else
            for (var index = 0; index < methods.length; index++) ...[
              if (index > 0) UIHelper.verticalSpace(10.h),
              SupplierPayoutMethodTile(method: methods[index]),
            ],
        ],
      ),
    );
  }
}
