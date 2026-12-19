import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/error_message.dart';
import '../../../../helpers/toast.dart';
import '../model/supplier_listing_batch_model.dart';
import 'controllers/supplier_listing_batch_detail_controller.dart';
import 'supplier_listing_batch_item_form_screen.dart';
import 'widgets/supplier_listing_batch_detail/supplier_batch_detail_shimmer.dart';
import 'widgets/supplier_listing_batch_detail/supplier_batch_dialogs.dart';
import 'widgets/supplier_listing_batch_detail/supplier_batch_draft_body.dart';
import 'widgets/supplier_listing_batch_detail/supplier_batch_review_body.dart';
import 'widgets/supplier_listing_batch_detail/supplier_batch_status_badge.dart';
import 'widgets/supplier_listing_batch_detail/supplier_batch_submit_bar.dart';

/// One listing batch: a draft lists its products with add, edit and remove
/// and can be archived or submitted for review; a submitted batch shows its
/// products read-only. Shows [batch] while it reloads. Pass a [controller]
/// to drive it from outside (tests); otherwise it creates one and loads on
/// open.
class SupplierListingBatchDetailScreen extends StatelessWidget {
  final SupplierListingBatchModel batch;
  final SupplierListingBatchDetailController? controller;

  const SupplierListingBatchDetailScreen({
    super.key,
    required this.batch,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _BatchDetailView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierListingBatchDetailController(batch)..refresh(),
      child: const _BatchDetailView(),
    );
  }
}

/// The page: the header, the batch below it and, for a loaded draft with
/// products, the submit bar.
class _BatchDetailView extends StatelessWidget {
  const _BatchDetailView();

  @override
  Widget build(BuildContext context) {
    final showSubmitBar = context
        .select<SupplierListingBatchDetailController, bool>(
          (c) => !c.isLoading && c.isDraft && c.batch.products > 0,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: const Column(
          children: [
            _BatchDetailHeader(),
            Expanded(child: _BatchDetailContent()),
          ],
        ),
        bottomNavigationBar: showSubmitBar
            ? SupplierBatchSubmitBar(
                onSubmit: () => _BatchDetailActions.submit(context),
              )
            : null,
      ),
    );
  }
}

/// Title, reference and status pill; rebuilt only when the batch changes.
class _BatchDetailHeader extends StatelessWidget {
  const _BatchDetailHeader();

  @override
  Widget build(BuildContext context) {
    final batch = context
        .select<
          SupplierListingBatchDetailController,
          SupplierListingBatchModel
        >((c) => c.batch);
    return HeroPageHeader(
      title: batch.title,
      subtitle: batch.reference,
      badge: SupplierBatchStatusBadge(batch: batch),
    );
  }
}

/// The placeholder while loading, then the draft (editable) or the
/// submitted batch, with pull to refresh.
class _BatchDetailContent extends StatelessWidget {
  const _BatchDetailContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierListingBatchDetailController>();
    final batch = controller.batch;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: controller.isLoading
          ? const SupplierBatchDetailShimmer()
          : controller.isDraft
          ? SupplierBatchDraftBody(
              batch: batch,
              onAddItem: () => _BatchDetailActions.openItemForm(context),
              onEditItem: (item) =>
                  _BatchDetailActions.openItemForm(context, item: item),
              onArchiveItem: (item) =>
                  _BatchDetailActions.archiveItem(context, item),
              onArchiveBatch: () => _BatchDetailActions.archiveBatch(context),
            )
          : SupplierBatchReviewBody(batch: batch),
    );
  }
}

/// What the batch buttons do. Each needs the batch's id; it asks first
/// where removing something, sends the request through the controller,
/// says how it went, then reloads the batch (or closes, after archiving
/// the whole batch).
abstract final class _BatchDetailActions {
  static Future<void> submit(BuildContext context) async {
    final controller = context.read<SupplierListingBatchDetailController>();
    if (!_hasLot(controller)) return;
    try {
      await controller.submit();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('Batch submitted for review'.tr);
      await controller.refresh(showLoader: false);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(error.apiErrorMessage);
    }
  }

  /// Adds a product, or edits [item]; reloads when the form saved.
  static Future<void> openItemForm(
    BuildContext context, {
    SupplierListingBatchItem? item,
  }) async {
    final controller = context.read<SupplierListingBatchDetailController>();
    if (!_hasLot(controller)) return;
    final changed = await Navigator.pushNamed(
      context,
      Routes.supplierListingBatchItemFormScreen,
      arguments: SupplierListingBatchItemFormArgs(
        lotId: controller.lotId,
        item: item,
      ),
    );
    if (changed == true && context.mounted) {
      await controller.refresh(showLoader: false);
    }
  }

  static Future<void> archiveItem(
    BuildContext context,
    SupplierListingBatchItem item,
  ) async {
    final controller = context.read<SupplierListingBatchDetailController>();
    if (!_hasLot(controller)) return;
    if (item.id.isEmpty) {
      ToastUtil.showErrorMessage('supplier_batch_item_id_missing'.tr);
      return;
    }
    final confirmed = await SupplierBatchDialogs.confirmRemoveItem(
      context,
      item,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await controller.archiveItem(item);
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('supplier_batch_item_archived'.tr);
      await controller.refresh(showLoader: false);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  static Future<void> archiveBatch(BuildContext context) async {
    final controller = context.read<SupplierListingBatchDetailController>();
    if (!_hasLot(controller)) return;
    final confirmed = await SupplierBatchDialogs.confirmArchiveBatch(context);
    if (!confirmed || !context.mounted) return;
    try {
      await controller.archiveBatch();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('supplier_batch_archived'.tr);
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// False, with a toast, when the batch has no id to send.
  static bool _hasLot(SupplierListingBatchDetailController controller) {
    if (controller.lotId.isNotEmpty) return true;
    ToastUtil.showErrorMessage('supplier_batch_missing_id'.tr);
    return false;
  }
}
