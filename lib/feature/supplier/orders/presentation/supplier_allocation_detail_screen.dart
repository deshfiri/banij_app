import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../model/supplier_allocation_model.dart';
import 'widgets/supplier_allocations/supplier_allocation_card.dart';
import '../../core/presentation/widgets/supplier_detail/supplier_detail_widgets.dart';
import '../../core/presentation/widgets/supplier_detail/supplier_reversal_rows.dart';

/// Allocated order detail (Allocated orders › a line): the order line with
/// its status, the supplier's rate and its payable (amounts, dates and the
/// reversals on it), and a way into the payable's own page
/// (`GET /supplier/allocations/{item}`).
class SupplierAllocationDetailScreen extends StatelessWidget {
  final String allocationId;

  /// Replaces the Rx call (tests).
  final Future<SupplierAllocationModel> Function()? load;

  const SupplierAllocationDetailScreen({super.key, required this.allocationId, this.load});

  @override
  Widget build(BuildContext context) {
    return SupplierDetailPage<SupplierAllocationModel>(
      load: load ?? () => supplierAllocationRxObj.fetchAllocation(allocationId),
      title: (allocation) =>
          allocation?.productName.isNotEmpty == true ? allocation!.productName : 'supplier_allocation_detail'.tr,
      subtitle: (allocation) =>
          allocation?.orderReference.isNotEmpty == true ? allocation!.orderReference : allocationId,
      errorMessage: 'supplier_detail_load_error'.tr,
      builder: (context, allocation) {
        final payable = allocation.payable;
        final placed = supplierDetailDate(allocation.placedAt);
        return [
          SupplierDetailSummary(
            label: payable == null ? 'supplier_payable_supplier_rate'.tr : 'supplier_payable_net'.tr,
            value: (payable == null ? allocation.supplierRate?.display : payable.netAmount?.display) ?? '',
            statusLabel: supplierOrderStatusLabel(allocation.orderStatus),
            statusTone: supplierOrderStatusTone(allocation.orderStatus),
            caption: placed.isEmpty ? '' : 'supplier_allocation_placed_on'.trParams({'date': placed}),
          ),
          UIHelper.verticalSpace(14.h),
          SupplierDetailSection(
            title: 'supplier_allocation_order_section'.tr,
            icon: Icons.receipt_long_outlined,
            rows: [
              SupplierDetailRow('supplier_payable_order'.tr, allocation.orderReference),
              SupplierDetailRow('supplier_allocation_order_status'.tr, supplierOrderStatusLabel(allocation.orderStatus)),
              SupplierDetailRow('supplier_payable_product'.tr, allocation.productName),
              SupplierDetailRow('supplier_payable_quantity'.tr, allocation.quantity?.toString() ?? ''),
              SupplierDetailRow('supplier_payable_supplier_rate'.tr, allocation.supplierRate?.display ?? ''),
              SupplierDetailRow('supplier_allocation_placed'.tr, placed),
              SupplierDetailRow('supplier_allocation_allocated'.tr, supplierDetailDate(allocation.allocatedAt)),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          if (payable == null)
            SupplierDetailNote(
              icon: Icons.hourglass_empty_rounded,
              color: AppColorsTheme.textMutedColor(context),
              text: 'supplier_allocation_no_payable'.tr,
            )
          else ...[
            SupplierDetailSection(
              title: 'supplier_allocation_payable'.tr,
              icon: Icons.payments_outlined,
              rows: [
                SupplierDetailRow('supplier_payable_reference'.tr, payable.reference),
                SupplierDetailRow(
                  'supplier_detail_status'.tr,
                  payable.statusLabel.isNotEmpty ? payable.statusLabel : supplierReadableStatus(payable.status),
                ),
                SupplierDetailRow('supplier_payable_gross'.tr, payable.grossAmount?.display ?? ''),
                SupplierDetailRow('supplier_payable_net'.tr, payable.netAmount?.display ?? '', emphasize: true),
                SupplierDetailRow('supplier_payable_delivered'.tr, supplierDetailDate(payable.deliveredAt)),
                SupplierDetailRow('supplier_payable_payment_settled'.tr, supplierDetailDate(payable.paymentSettledAt)),
                SupplierDetailRow('supplier_payable_eligible_at'.tr, supplierDetailDate(payable.eligibleAt)),
              ],
              child: _viewPayableButton(context, payable),
            ),
            if (payable.reversals.isNotEmpty) ...[
              UIHelper.verticalSpace(12.h),
              SupplierDetailSection(
                title: 'supplier_payable_reversals'.tr,
                icon: Icons.undo_rounded,
                child: Column(
                  children: [
                    for (var i = 0; i < payable.reversals.length; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Divider(height: 1, color: AppColorsTheme.borderColor(context)),
                        ),
                      SupplierReversalRows(reversal: payable.reversals[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ];
      },
    );
  }

  /// Opens the payable's own page; nothing when it has no id.
  Widget? _viewPayableButton(BuildContext context, SupplierAllocationPayable payable) {
    final id = payable.id.isNotEmpty ? payable.id : payable.reference;
    if (id.isEmpty) return null;
    return SizedBox(
      width: double.infinity,
      height: 42.h,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.pushNamed(context, Routes.supplierPayableDetailScreen, arguments: id),
        icon: Icon(Icons.open_in_new_rounded, size: 16.sp),
        label: Text('supplier_allocation_view_payable'.tr, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800)),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          side: BorderSide(color: primaryOrange.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        ),
      ),
    );
  }
}

/// One reversal: amount, quantity, reason, wallet reference and date.
