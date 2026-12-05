import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/supplier_payable_model.dart';
import 'controllers/supplier_payables_controller.dart';
import 'widgets/supplier_payables/supplier_payable_total_cards.dart';

/// Supplier payables: the standard header, the Pending / Eligible / Settled
/// totals (tap one to filter the list to it) and the paged payables list.
/// Pass a [controller] to drive it from outside (tests); otherwise it
/// creates one and loads on open.
class SupplierPayablesScreen extends StatelessWidget {
  final SupplierPayablesController? controller;

  const SupplierPayablesScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _SupplierPayablesView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierPayablesController()..refresh(),
      child: const _SupplierPayablesView(),
    );
  }
}

class _SupplierPayablesView extends StatelessWidget {
  const _SupplierPayablesView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierPayablesController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_payables'.tr,
              subtitle: 'supplier_payables_subtitle'.tr,
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                backgroundColor: AppColorsTheme.cardBg(context),
                onRefresh: () => controller.refresh(showLoader: false),
                child: _buildList(context, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Totals and the active filter on top of the rows (or a loading, error
  /// or empty state), all in one scroll so pull to refresh works anywhere.
  Widget _buildList(BuildContext context, SupplierPayablesController controller) {
    final padding = EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h);
    final activeStage = SupplierPayableStage.of(controller.selectedStatus);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SupplierPayableTotalCards(
          totalFor: controller.totalFor,
          selected: controller.selectedStatus,
          onSelect: controller.toggleStatus,
        ),
        if (activeStage != null) ...[
          UIHelper.verticalSpace(12.h),
          SupplierPayableFilterPill(stage: activeStage, onClear: () => controller.loadList(status: '')),
        ],
        UIHelper.verticalSpace(16.h),
      ],
    );

    final items = controller.items;
    if (items.isEmpty) {
      final List<Widget> state;
      if (controller.isLoading) {
        state = [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) UIHelper.verticalSpace(10.h),
            const _PayableShimmer(),
          ],
        ];
      } else if (controller.error != null) {
        state = [
          SizedBox(
            height: 240.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_payables_load_error'.tr,
              subtitle: controller.error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => controller.loadList(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ];
      } else {
        state = [
          SizedBox(
            height: 240.h,
            child: EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              message: 'supplier_payables_empty'.tr,
            ),
          ),
        ];
      }
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [header, ...state],
      );
    }

    final showFooter = controller.hasMore || controller.isLoadingMore || controller.loadMoreFailed;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: 1 + items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, index) => index == 0 ? const SizedBox.shrink() : UIHelper.verticalSpace(10.h),
      itemBuilder: (context, index) {
        if (index == 0) return header;
        final row = index - 1;
        if (row >= items.length) {
          return _LoadMorePayables(
            isLoading: controller.isLoadingMore,
            failed: controller.loadMoreFailed,
            onTap: controller.loadMore,
          );
        }
        return _SupplierPayableTile(payable: items[row]);
      },
    );
  }
}

class _SupplierPayableTile extends StatelessWidget {
  final SupplierPayableModel payable;

  const _SupplierPayableTile({required this.payable});

  @override
  Widget build(BuildContext context) {
    final tone = _payableToneColor(context, payable.statusTone);
    final amount = payable.netAmount?.display ?? '—';

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          Routes.supplierPayableDetailScreen,
          arguments: payable.id.isNotEmpty ? payable.id : payable.reference,
        ),
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColorsTheme.borderColor(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      payable.productName.isEmpty
                          ? 'supplier_payable_item'.tr
                          : payable.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  _StatusBadge(
                    label: payable.statusLabel.isEmpty
                        ? payable.status
                        : payable.statusLabel,
                    color: tone,
                  ),
                ],
              ),
              if (payable.variantLabel.isNotEmpty) ...[
                UIHelper.verticalSpace(3.h),
                Text(
                  payable.variantLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
              UIHelper.verticalSpace(10.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PayableMetaLine(
                          label: 'supplier_payable_reference'.tr,
                          value: payable.reference,
                        ),
                        if (payable.orderReference.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          _PayableMetaLine(
                            label: 'supplier_payable_order'.tr,
                            value: payable.orderReference,
                          ),
                        ],
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amount,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: primaryOrange,
                        ),
                      ),
                      Text(
                        'supplier_payable_net'.tr,
                        style: TextStyle(
                          fontSize: 9.5.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              UIHelper.verticalSpace(8.h),
              Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 14.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                  UIHelper.horizontalSpace(5.w),
                  Expanded(
                    child: Text(
                      '${'supplier_payable_quantity'.tr}: ${payable.quantity}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PayableMetaLine extends StatelessWidget {
  final String label;
  final String value;

  const _PayableMetaLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Text(
      '$label: $value',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.sp,
        color: AppColorsTheme.textMutedColor(context),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.36)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _LoadMorePayables extends StatelessWidget {
  final bool isLoading;
  final bool failed;
  final VoidCallback onTap;

  const _LoadMorePayables({
    required this.isLoading,
    required this.failed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: isLoading
            ? SizedBox(
                width: 16.w,
                height: 16.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(failed ? Icons.refresh_rounded : Icons.expand_more_rounded),
        label: Text(failed ? 'Retry'.tr : 'supplier_payables_load_more'.tr),
      ),
    );
  }
}

class _PayableShimmer extends StatelessWidget {
  const _PayableShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 142.h,
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(18.r),
      ),
    );
  }
}

Color _payableToneColor(BuildContext context, String tone) {
  switch (tone.toLowerCase()) {
    case 'success':
    case 'positive':
    case 'settled':
      return successGreen;
    case 'warning':
    case 'pending':
      return warningYellow;
    case 'danger':
    case 'error':
    case 'negative':
      return errorRed;
    case 'info':
      return infoBlue;
    default:
      return AppColorsTheme.textMutedColor(context);
  }
}
