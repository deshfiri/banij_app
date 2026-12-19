import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../model/supplier_withdrawal_detail_model.dart';
import '../../core/presentation/widgets/supplier_detail/supplier_detail_widgets.dart';

/// A withdrawal status in the app's language (API label, then the raw value
/// made readable, as fallbacks).
String supplierWithdrawalStatusLabel(String status, [String apiLabel = '']) {
  final key = 'supplier_withdrawal_status_$status';
  final translated = key.tr;
  if (translated != key) return translated;
  return apiLabel.isNotEmpty ? apiLabel : supplierReadableStatus(status);
}

/// Withdrawal detail (Withdrawals › a withdrawal): the amount and status,
/// why it failed when it did, where it is paid, its timeline and status
/// history (`GET /supplier/withdrawals/{id}`).
class SupplierWithdrawalDetailScreen extends StatelessWidget {
  final String withdrawalId;

  /// Replaces the API call (tests).
  final Future<SupplierWithdrawalDetailModel> Function()? load;

  const SupplierWithdrawalDetailScreen({super.key, required this.withdrawalId, this.load});

  @override
  Widget build(BuildContext context) {
    return SupplierDetailPage<SupplierWithdrawalDetailModel>(
      load: load ?? () => supplierWithdrawalRxObj.fetchWithdrawal(withdrawalId),
      title: (_) => 'supplier_withdrawal_detail'.tr,
      subtitle: (withdrawal) => withdrawal?.reference.isNotEmpty == true ? withdrawal!.reference : withdrawalId,
      errorMessage: 'supplier_detail_load_error'.tr,
      builder: (context, withdrawal) {
        final payout = withdrawal.payout;
        final requested = supplierDetailDate(withdrawal.requestedAt);
        return [
          SupplierDetailSummary(
            label: 'supplier_withdrawal_amount'.tr,
            value: withdrawal.amount?.display ?? '',
            statusLabel: supplierWithdrawalStatusLabel(withdrawal.status, withdrawal.statusLabel),
            statusTone: withdrawal.statusTone,
            caption: requested.isEmpty ? '' : 'supplier_withdrawal_requested_on'.trParams({'date': requested}),
          ),
          if (withdrawal.failureReason.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            SupplierDetailNote(icon: Icons.error_outline_rounded, color: errorRed, text: withdrawal.failureReason),
          ],
          UIHelper.verticalSpace(14.h),
          SupplierDetailSection(
            title: 'supplier_withdrawal_paid_to'.tr,
            icon: Icons.account_balance_outlined,
            rows: [
              SupplierDetailRow('supplier_withdrawal_method'.tr, payout.typeLabel),
              SupplierDetailRow('supplier_withdrawal_account'.tr, payout.label),
              SupplierDetailRow('supplier_withdrawal_number'.tr, payout.maskedNumber),
              SupplierDetailRow('supplier_withdrawal_bank'.tr, payout.bankName),
              SupplierDetailRow('supplier_withdrawal_branch'.tr, payout.branchName),
              SupplierDetailRow('supplier_withdrawal_district'.tr, payout.district),
              SupplierDetailRow('supplier_withdrawal_routing'.tr, payout.routingNumber),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          SupplierDetailSection(
            title: 'supplier_payable_timeline'.tr,
            icon: Icons.timeline_rounded,
            rows: [
              SupplierDetailRow('supplier_withdrawal_requested'.tr, requested),
              SupplierDetailRow('supplier_withdrawal_decided'.tr, supplierDetailDate(withdrawal.decidedAt)),
              SupplierDetailRow('supplier_withdrawal_paid'.tr, supplierDetailDate(withdrawal.paidAt)),
              SupplierDetailRow('supplier_withdrawal_external_ref'.tr, withdrawal.externalReference, emphasize: true),
            ],
          ),
          if (withdrawal.history.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            SupplierDetailSection(
              title: 'supplier_payable_history'.tr,
              icon: Icons.history_rounded,
              child: SupplierStatusTimeline(history: withdrawal.history, labelFor: supplierWithdrawalStatusLabel),
            ),
          ],
        ];
      },
    );
  }
}
