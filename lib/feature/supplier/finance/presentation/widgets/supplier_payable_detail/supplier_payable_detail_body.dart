import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_payable_model.dart';
import 'supplier_payable_date_format.dart';
import 'supplier_payable_detail_section.dart';
import 'supplier_payable_detail_status_badge.dart';
import 'supplier_payable_history_tile.dart';
import 'supplier_payable_reversal_tile.dart';

/// A loaded payable: the net amount and status on the hero card, then the
/// product, the amount breakdown, the timeline and, when there are any,
/// the reversals and the status history.
class SupplierPayableDetailBody extends StatelessWidget {
  final SupplierPayableModel payable;

  const SupplierPayableDetailBody({super.key, required this.payable});

  @override
  Widget build(BuildContext context) {
    final statusColor = supplierPayableDetailStatusColor(
      context,
      payable.statusTone,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        Container(
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColorsTheme.homeHeroGradient(context),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withValues(alpha: 0.16),
                blurRadius: 14.r,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'supplier_payable_net'.tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                  SupplierPayableDetailStatusBadge(
                    label: payable.statusLabel.isEmpty
                        ? payable.status
                        : payable.statusLabel,
                    color: statusColor,
                  ),
                ],
              ),
              UIHelper.verticalSpace(6.h),
              Text(
                payable.netAmount?.display ?? '—',
                style: TextStyle(
                  fontSize: 27.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              if (payable.reference.isNotEmpty) ...[
                UIHelper.verticalSpace(5.h),
                Text(
                  '${'supplier_payable_reference'.tr}: ${payable.reference}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ],
          ),
        ),
        UIHelper.verticalSpace(14.h),
        SupplierPayableDetailSection(
          title: 'supplier_payable_product_details'.tr,
          icon: Icons.inventory_2_outlined,
          rows: [
            SupplierPayableDetailRow(
              'supplier_payable_order'.tr,
              payable.orderReference,
            ),
            SupplierPayableDetailRow(
              'supplier_payable_product'.tr,
              payable.productName,
            ),
            SupplierPayableDetailRow(
              'supplier_payable_variant'.tr,
              payable.variantLabel,
            ),
            SupplierPayableDetailRow(
              'supplier_payable_quantity'.tr,
              payable.quantity.toString(),
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        SupplierPayableDetailSection(
          title: 'supplier_payable_amount_breakdown'.tr,
          icon: Icons.payments_outlined,
          rows: [
            SupplierPayableDetailRow(
              'supplier_payable_supplier_rate'.tr,
              payable.supplierRate?.display ?? '',
            ),
            SupplierPayableDetailRow(
              'supplier_payable_gross'.tr,
              payable.grossAmount?.display ?? '',
            ),
            SupplierPayableDetailRow(
              'supplier_payable_net'.tr,
              payable.netAmount?.display ?? '',
              emphasize: true,
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        SupplierPayableDetailSection(
          title: 'supplier_payable_timeline'.tr,
          icon: Icons.timeline_rounded,
          rows: [
            SupplierPayableDetailRow(
              'supplier_payable_created'.tr,
              formatSupplierPayableDate(payable.createdAt),
            ),
            SupplierPayableDetailRow(
              'supplier_payable_delivered'.tr,
              formatSupplierPayableDate(payable.deliveredAt),
            ),
            SupplierPayableDetailRow(
              'supplier_payable_payment_settled'.tr,
              formatSupplierPayableDate(payable.paymentSettledAt),
            ),
            SupplierPayableDetailRow(
              'supplier_payable_eligible_at'.tr,
              formatSupplierPayableDate(payable.eligibleAt),
            ),
            SupplierPayableDetailRow(
              'supplier_payable_settled_at'.tr,
              formatSupplierPayableDate(payable.settledAt),
            ),
            SupplierPayableDetailRow(
              'supplier_payable_settlement_reference'.tr,
              payable.settlementReference,
            ),
          ],
        ),
        if (payable.reversals.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          SupplierPayableDetailSection(
            title: 'supplier_payable_reversals'.tr,
            icon: Icons.undo_rounded,
            child: Column(
              children: [
                for (var index = 0; index < payable.reversals.length; index++)
                  SupplierPayableReversalTile(
                    reversal: payable.reversals[index],
                    showDivider: index < payable.reversals.length - 1,
                  ),
              ],
            ),
          ),
        ],
        if (payable.history.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          SupplierPayableDetailSection(
            title: 'supplier_payable_history'.tr,
            icon: Icons.history_rounded,
            child: Column(
              children: [
                for (var index = 0; index < payable.history.length; index++)
                  SupplierPayableHistoryTile(
                    history: payable.history[index],
                    isLast: index == payable.history.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
