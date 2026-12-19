import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_allocation_model.dart';
import '../../../../core/presentation/widgets/supplier_status_pill.dart';

/// Tone of an order status for its pill: delivered / completed green,
/// moving through fulfilment blue, waiting orange, failed / cancelled red,
/// returned / refunded grey.
String supplierOrderStatusTone(String status) => switch (status) {
      'delivered' || 'completed' => 'success',
      'cancelled' || 'delivery_failed' => 'danger',
      'returned' || 'refunded' || 'partially_refunded' => 'neutral',
      'confirmed' ||
      'paid' ||
      'processing' ||
      'stock_reserved' ||
      'ready_for_fulfillment' ||
      'picking' ||
      'packing' ||
      'ready_for_pickup' ||
      'courier_assigned' ||
      'shipped' ||
      'in_transit' =>
        'info',
      _ => 'warning',
    };

/// The translated order status ("Ready for fulfillment"); the raw value made
/// readable when there is no translation for it.
String supplierOrderStatusLabel(String status) {
  if (status.isEmpty) return '';
  final key = 'order_status_$status';
  final translated = key.tr;
  if (translated != key) return translated;
  final words = status.replaceAll('_', ' ');
  return words[0].toUpperCase() + words.substring(1);
}

/// One allocated order line: product, order reference and date with the
/// order status; quantity, the supplier's rate and the gross amount; then
/// the payable with its status and net amount. Tapping opens the line's
/// detail ([onTap]).
class SupplierAllocationCard extends StatelessWidget {
  final SupplierAllocationModel allocation;
  final VoidCallback? onTap;

  const SupplierAllocationCard({super.key, required this.allocation, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);
    final border = AppColorsTheme.borderColor(context);
    final radius = BorderRadius.circular(18.r);
    final payable = allocation.payable;
    final date = allocation.date;
    final subtitle = [
      allocation.orderReference,
      if (date != null) DateFormat('d MMM yyyy').format(date.toLocal()),
    ].where((part) => part.isNotEmpty).join(' · ');
    final statusLabel = supplierOrderStatusLabel(allocation.orderStatus);

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.16), width: 1.w),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product, order reference · date, order status.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: primaryOrange.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(Icons.inventory_2_outlined, color: primaryOrange, size: 20.sp),
                  ),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          allocation.productName.isEmpty ? allocation.orderReference : allocation.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            height: 1.25,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.sp, color: muted),
                          ),
                        ],
                        // On its own line so the name and date keep the full width.
                        if (statusLabel.isNotEmpty) ...[
                          UIHelper.verticalSpace(7.h),
                          SupplierStatusPill(label: statusLabel, tone: supplierOrderStatusTone(allocation.orderStatus)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              UIHelper.verticalSpace(12.h),
              // Quantity · supplier rate · gross.
              Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: AppColorsTheme.innerCardBg(context),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _Figure(
                          label: 'supplier_payable_quantity'.tr,
                          value: allocation.quantity?.toString() ?? '—',
                        ),
                      ),
                      VerticalDivider(width: 1, thickness: 1, color: border),
                      Expanded(
                        child: _Figure(
                          label: 'supplier_payable_supplier_rate'.tr,
                          value: allocation.supplierRate?.display ?? '—',
                        ),
                      ),
                      VerticalDivider(width: 1, thickness: 1, color: border),
                      Expanded(
                        child: _Figure(
                          label: 'supplier_payable_gross'.tr,
                          value: payable?.grossAmount?.display ?? '—',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              if (payable == null)
                Row(
                  children: [
                    Icon(Icons.hourglass_empty_rounded, size: 15.sp, color: muted),
                    UIHelper.horizontalSpace(6.w),
                    Expanded(
                      child: Text(
                        'supplier_allocation_no_payable'.tr,
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: muted),
                      ),
                    ),
                    if (onTap != null) Icon(Icons.chevron_right_rounded, size: 20.sp, color: muted),
                  ],
                )
              else
                _PayableRow(payable: payable, showChevron: onTap != null),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small label over a bold value, centred.
class _Figure extends StatelessWidget {
  final String label;
  final String value;

  const _Figure({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMutedColor(context)),
          ),
          UIHelper.verticalSpace(3.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Payable · PAY-0001" with its status pill, and the net amount.
class _PayableRow extends StatelessWidget {
  final SupplierAllocationPayable payable;
  final bool showChevron;

  const _PayableRow({required this.payable, required this.showChevron});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final heading = [
      'supplier_allocation_payable'.tr,
      if (payable.reference.isNotEmpty) payable.reference,
    ].join(' · ');
    final statusLabel = payable.statusLabel.isNotEmpty ? payable.statusLabel : supplierOrderStatusLabel(payable.status);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                heading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: muted),
              ),
              if (statusLabel.isNotEmpty) ...[
                UIHelper.verticalSpace(5.h),
                SupplierStatusPill(label: statusLabel, tone: payable.statusTone.isNotEmpty ? payable.statusTone : 'neutral'),
              ],
            ],
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              payable.netAmount?.display ?? '—',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w900, color: primaryOrange),
            ),
            Text('supplier_payable_net'.tr, style: TextStyle(fontSize: 9.5.sp, color: muted)),
          ],
        ),
        if (showChevron) ...[
          UIHelper.horizontalSpace(4.w),
          Icon(Icons.chevron_right_rounded, size: 20.sp, color: muted),
        ],
      ],
    );
  }
}
