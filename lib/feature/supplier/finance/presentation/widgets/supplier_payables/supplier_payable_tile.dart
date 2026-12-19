import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_payable_model.dart';
import 'supplier_payable_meta_line.dart';
import 'supplier_payable_status_badge.dart';

/// One payable in the list: the product and variant, the status, the
/// reference and order, the net amount and the quantity; tapping calls
/// [onTap].
class SupplierPayableTile extends StatelessWidget {
  final SupplierPayableModel payable;

  /// Opens the payable's detail.
  final VoidCallback onTap;

  const SupplierPayableTile({
    super.key,
    required this.payable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tone = supplierPayableToneColor(context, payable.statusTone);
    final amount = payable.netAmount?.display ?? '—';

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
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
                  SupplierPayableStatusBadge(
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
                        SupplierPayableMetaLine(
                          label: 'supplier_payable_reference'.tr,
                          value: payable.reference,
                        ),
                        if (payable.orderReference.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          SupplierPayableMetaLine(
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
