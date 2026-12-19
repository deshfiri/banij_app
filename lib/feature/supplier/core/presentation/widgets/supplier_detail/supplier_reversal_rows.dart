import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../finance/model/supplier_payable_model.dart';
import 'supplier_detail_widgets.dart';

/// One reversal on a payable as label/value rows: the amount (in red),
/// quantity, reason, wallet reference and date; empty values are left out.
class SupplierReversalRows extends StatelessWidget {
  final SupplierPayableReversalModel reversal;

  const SupplierReversalRows({super.key, required this.reversal});

  @override
  Widget build(BuildContext context) {
    final rows = [
      SupplierDetailRow('supplier_payable_reversal_amount'.tr, reversal.amount?.display ?? '', emphasize: true),
      SupplierDetailRow('supplier_payable_quantity'.tr, reversal.quantity > 0 ? '${reversal.quantity}' : ''),
      SupplierDetailRow('supplier_payable_reason'.tr, reversal.reason),
      SupplierDetailRow('supplier_payable_wallet_reference'.tr, reversal.walletReference),
      SupplierDetailRow('supplier_payable_created'.tr, supplierDetailDate(reversal.createdAt)),
    ].where((row) => row.value.isNotEmpty).toList();
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) UIHelper.verticalSpace(8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(rows[i].label, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
              ),
              UIHelper.horizontalSpace(12.w),
              Flexible(
                child: Text(
                  rows[i].value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: rows[i].emphasize ? errorRed : AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
