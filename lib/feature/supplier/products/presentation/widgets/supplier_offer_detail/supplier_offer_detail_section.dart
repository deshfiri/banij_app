import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// One label and value in a [SupplierOfferDetailSection].
class SupplierOfferDetailRow {
  final String label;
  final String value;

  const SupplierOfferDetailRow(this.label, this.value);
}

/// A titled card of label/value rows; rows with no value are left out.
class SupplierOfferDetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<SupplierOfferDetailRow> rows;

  const SupplierOfferDetailSection({
    super.key,
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.where((row) => row.value.isNotEmpty).toList();
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          for (var index = 0; index < visibleRows.length; index++) ...[
            _OfferInfoRow(row: visibleRows[index]),
            if (index < visibleRows.length - 1) UIHelper.verticalSpace(10.h),
          ],
        ],
      ),
    );
  }
}

/// The label on the left, the value on the right.
class _OfferInfoRow extends StatelessWidget {
  final SupplierOfferDetailRow row;

  const _OfferInfoRow({required this.row});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            row.label,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
        ),
        UIHelper.horizontalSpace(12.w),
        Flexible(
          child: Text(
            row.value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}
