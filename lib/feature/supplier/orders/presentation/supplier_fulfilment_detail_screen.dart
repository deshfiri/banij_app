import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../model/supplier_fulfilment_model.dart';
import '../../core/presentation/widgets/supplier_detail/supplier_detail_widgets.dart';
import 'widgets/supplier_fulfilment/supplier_fulfilment_card.dart';

/// A fulfilment status value in the app's language.
String supplierFulfilmentStatusText(String status) {
  final key = 'supplier_fulfilment_status_$status';
  final translated = key.tr;
  return translated == key ? supplierReadableStatus(status) : translated;
}

/// Fulfilment commitment detail (Fulfilment › a commitment): quantity and
/// status, the confirmation deadline or why it failed / was cancelled, the
/// commitment's terms and dates, and its status history with who made each
/// change (`GET /supplier/fulfilment/{id}`).
class SupplierFulfilmentDetailScreen extends StatelessWidget {
  final String commitmentId;

  /// Replaces the Rx call (tests).
  final Future<SupplierFulfilmentModel> Function()? load;

  /// Now, for the confirmation deadline (tests pass a fixed time).
  final DateTime? now;

  const SupplierFulfilmentDetailScreen({super.key, required this.commitmentId, this.load, this.now});

  @override
  Widget build(BuildContext context) {
    return SupplierDetailPage<SupplierFulfilmentModel>(
      load: load ?? () => supplierFulfilmentRxObj.fetchCommitment(commitmentId),
      title: (commitment) =>
          commitment?.productName.isNotEmpty == true ? commitment!.productName : 'supplier_fulfilment_detail'.tr,
      subtitle: (commitment) => commitment?.reference.isNotEmpty == true ? commitment!.reference : commitmentId,
      errorMessage: 'supplier_detail_load_error'.tr,
      builder: (context, commitment) {
        final supplyMode = supplierSupplyModeLabel(commitment);
        final lead = commitment.leadTimeDays;
        final confirmationDue = commitment.confirmationDue;
        final overdue = confirmationDue != null && confirmationDue.isBefore(now ?? DateTime.now());
        return [
          SupplierDetailSummary(
            label: 'supplier_payable_quantity'.tr,
            value: commitment.quantity?.toString() ?? '',
            statusLabel: supplierFulfilmentStatusLabel(commitment),
            statusTone: commitment.statusTone,
            caption: [supplyMode, if (commitment.sku.isNotEmpty) 'supplier_fulfilment_sku'.trParams({'sku': commitment.sku})]
                .where((part) => part.isNotEmpty)
                .join(' · '),
          ),
          if (commitment.isAwaitingConfirmation && confirmationDue != null) ...[
            UIHelper.verticalSpace(12.h),
            SupplierDetailNote(
              icon: overdue ? Icons.warning_amber_rounded : Icons.timer_outlined,
              color: overdue ? errorRed : warningYellow,
              text: (overdue ? 'supplier_fulfilment_confirm_overdue' : 'supplier_fulfilment_confirm_by')
                  .trParams({'date': supplierDetailDate(commitment.confirmationDueAt)}),
            ),
          ],
          if (commitment.failedReason.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            SupplierDetailNote(
              icon: Icons.error_outline_rounded,
              color: errorRed,
              text: 'supplier_fulfilment_failed_reason'.trParams({'reason': commitment.failedReason}),
            ),
          ],
          if (commitment.cancelledReason.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            SupplierDetailNote(
              icon: Icons.block_rounded,
              color: AppColorsTheme.textMutedColor(context),
              text: 'supplier_fulfilment_cancelled_reason'.trParams({'reason': commitment.cancelledReason}),
            ),
          ],
          UIHelper.verticalSpace(14.h),
          SupplierDetailSection(
            title: 'supplier_fulfilment_section'.tr,
            icon: Icons.assignment_outlined,
            rows: [
              SupplierDetailRow('supplier_fulfilment_reference'.tr, commitment.reference),
              SupplierDetailRow('supplier_fulfilment_sku_label'.tr, commitment.sku),
              SupplierDetailRow('supplier_fulfilment_supply_mode'.tr, supplyMode),
              SupplierDetailRow(
                'supplier_fulfilment_lead_time'.tr,
                lead == null ? '' : 'supplier_fulfilment_lead_days'.trParams({'count': '$lead'}),
              ),
              SupplierDetailRow('supplier_fulfilment_due'.tr, supplierDetailDate(commitment.dueAt)),
              SupplierDetailRow('supplier_fulfilment_confirm_deadline'.tr, supplierDetailDate(commitment.confirmationDueAt)),
              SupplierDetailRow('supplier_fulfilment_expected_label'.tr, supplierDetailDate(commitment.expectedReadyAt), emphasize: true),
            ],
          ),
          if (commitment.history.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            SupplierDetailSection(
              title: 'supplier_payable_history'.tr,
              icon: Icons.history_rounded,
              child: SupplierStatusTimeline(history: commitment.history, labelFor: supplierFulfilmentStatusText),
            ),
          ],
        ];
      },
    );
  }
}
