import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/error_message.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/supplier_fulfilment_model.dart';
import 'controllers/supplier_fulfilment_controller.dart';
import 'widgets/supplier_fulfilment/supplier_fulfilment_card.dart';
import 'widgets/supplier_fulfilment/supplier_fulfilment_dialogs.dart';

/// Fulfilment (Operations › Fulfilment): the supplier's commitments, newest
/// first, each with the moves allowed now (confirm, decline, start
/// preparing, mark ready). Pass a [controller] to drive it from outside
/// (tests); otherwise it creates one and loads on open.
class SupplierFulfilmentScreen extends StatelessWidget {
  final SupplierFulfilmentController? controller;

  const SupplierFulfilmentScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _SupplierFulfilmentView());
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierFulfilmentController()..refresh(),
      child: const _SupplierFulfilmentView(),
    );
  }
}

class _SupplierFulfilmentView extends StatelessWidget {
  const _SupplierFulfilmentView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierFulfilmentController>();
    final total = controller.total;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_op_fulfilment'.tr,
              subtitle: 'supplier_fulfilment_subtitle'.tr,
              trailing: total == null ? null : HeroCountPill(label: 'supplier_fulfilment_count'.trParams({'count': '$total'})),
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

  Widget _buildList(BuildContext context, SupplierFulfilmentController controller) {
    final padding = EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h);
    final items = controller.items;

    if (items.isEmpty) {
      final List<Widget> state;
      if (controller.isLoading) {
        state = [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) UIHelper.verticalSpace(12.h),
            Container(
              height: 210.h,
              decoration: BoxDecoration(
                color: AppColorsTheme.shimmerBase(context),
                borderRadius: BorderRadius.circular(18.r),
              ),
            ),
          ],
        ];
      } else if (controller.error != null) {
        final error = controller.error!;
        state = [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_fulfilment_load_error'.tr,
              subtitle: error.isEmpty ? null : error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => controller.refresh(),
              style: TextButton.styleFrom(foregroundColor: primaryOrange),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ];
      } else {
        state = [
          SizedBox(
            height: 300.h,
            child: EmptyStateWidget(
              icon: Icons.assignment_turned_in_outlined,
              message: 'supplier_fulfilment_empty'.tr,
            ),
          ),
        ];
      }
      return ListView(physics: const AlwaysScrollableScrollPhysics(), padding: padding, children: state);
    }

    final showFooter = controller.hasMore || controller.isLoadingMore || controller.loadMoreFailed;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(12.h),
      itemBuilder: (context, index) {
        if (index >= items.length) return _LoadMore(controller: controller);
        final commitment = items[index];
        return SupplierFulfilmentCard(
          commitment: commitment,
          busy: controller.busyIds.contains(commitment.id),
          onAction: (action) => _runAction(context, controller, commitment, action),
        );
      },
    );
  }

  /// Asks what the move needs (a reason to decline, a ready date when the
  /// commitment requires one, otherwise a yes/no), sends it and tells how
  /// it went.
  static Future<void> _runAction(
    BuildContext context,
    SupplierFulfilmentController controller,
    SupplierFulfilmentModel commitment,
    String action,
  ) async {
    String? reason;
    DateTime? expectedReadyAt;
    switch (action) {
      case SupplierFulfilmentAction.decline:
        reason = await SupplierFulfilmentDialogs.askDeclineReason(context);
        if (reason == null) return;
      case SupplierFulfilmentAction.confirm when commitment.needsExpectedReadyAt:
        expectedReadyAt = await SupplierFulfilmentDialogs.pickExpectedReady(context, initial: commitment.expectedReady);
        if (expectedReadyAt == null) return;
      default:
        final (title, message) = switch (action) {
          SupplierFulfilmentAction.confirm => (
              'supplier_fulfilment_confirm_title'.tr,
              'supplier_fulfilment_confirm_msg'.trParams({
                'quantity': '${commitment.quantity ?? ''}',
                'product': commitment.productName,
              }),
            ),
          SupplierFulfilmentAction.startPreparing => (
              'supplier_fulfilment_start_title'.tr,
              'supplier_fulfilment_start_msg'.tr,
            ),
          SupplierFulfilmentAction.markReady => (
              'supplier_fulfilment_ready_title'.tr,
              'supplier_fulfilment_ready_msg'.tr,
            ),
          _ => (supplierFulfilmentActionLabel(action), ''),
        };
        final confirmed = await SupplierFulfilmentDialogs.confirmMove(
          context,
          title: title,
          message: message,
          confirmLabel: supplierFulfilmentActionLabel(action),
        );
        if (!confirmed) return;
    }

    try {
      await controller.advance(commitment, action, reason: reason, expectedReadyAt: expectedReadyAt);
      ToastUtil.showSuccessMessage('supplier_fulfilment_updated'.tr);
    } catch (e) {
      final message = e.apiErrorMessage;
      ToastUtil.showErrorMessage(
        message.contains('DioException') || message.contains('Failure') ? 'supplier_fulfilment_update_failed'.tr : message,
      );
    }
  }
}

class _LoadMore extends StatelessWidget {
  final SupplierFulfilmentController controller;

  const _LoadMore({required this.controller});

  @override
  Widget build(BuildContext context) {
    final loading = controller.isLoadingMore;
    final failed = controller.loadMoreFailed;
    return Center(
      child: TextButton.icon(
        onPressed: loading ? null : controller.loadMore,
        style: TextButton.styleFrom(foregroundColor: primaryOrange),
        icon: loading
            ? SizedBox(width: 16.w, height: 16.w, child: const CircularProgressIndicator(strokeWidth: 2))
            : Icon(failed ? Icons.refresh_rounded : Icons.expand_more_rounded),
        label: Text(failed ? 'Retry'.tr : 'supplier_payables_load_more'.tr),
      ),
    );
  }
}
