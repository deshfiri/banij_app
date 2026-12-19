import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_payable_model.dart';
import 'supplier_payable_date_format.dart';
import 'supplier_payable_detail_section.dart';

/// One reversal: its amount, and its quantity, reason, wallet reference
/// and date when known; [showDivider] separates it from the next.
class SupplierPayableReversalTile extends StatelessWidget {
  final SupplierPayableReversalModel reversal;
  final bool showDivider;

  const SupplierPayableReversalTile({
    super.key,
    required this.reversal,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: showDivider ? 12.h : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SupplierPayableInfoRow(
            row: SupplierPayableDetailRow(
              'supplier_payable_reversal_amount'.tr,
              reversal.amount?.display ?? '—',
              emphasize: true,
            ),
          ),
          if (reversal.quantity > 0) ...[
            UIHelper.verticalSpace(8.h),
            SupplierPayableInfoRow(
              row: SupplierPayableDetailRow(
                'supplier_payable_quantity'.tr,
                reversal.quantity.toString(),
              ),
            ),
          ],
          if (reversal.reason.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            SupplierPayableInfoRow(
              row: SupplierPayableDetailRow(
                'supplier_payable_reason'.tr,
                reversal.reason,
              ),
            ),
          ],
          if (reversal.walletReference.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            SupplierPayableInfoRow(
              row: SupplierPayableDetailRow(
                'supplier_payable_wallet_reference'.tr,
                reversal.walletReference,
              ),
            ),
          ],
          if (reversal.createdAt.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            SupplierPayableInfoRow(
              row: SupplierPayableDetailRow(
                'supplier_payable_created'.tr,
                formatSupplierPayableDate(reversal.createdAt),
              ),
            ),
          ],
          if (showDivider) ...[
            UIHelper.verticalSpace(12.h),
            Divider(height: 1, color: AppColorsTheme.borderColor(context)),
          ],
        ],
      ),
    );
  }
}
