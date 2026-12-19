import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// A titled card with an icon: label and value [rows] (rows without a
/// value are left out) and/or any [child].
class SupplierPayableDetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<SupplierPayableDetailRow>? rows;
  final Widget? child;

  const SupplierPayableDetailSection({
    super.key,
    required this.title,
    required this.icon,
    this.rows,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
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
          if (rows != null)
            for (var index = 0; index < rows!.length; index++) ...[
              if (rows![index].value.isNotEmpty)
                SupplierPayableInfoRow(row: rows![index]),
              if (index < rows!.length - 1 &&
                  rows![index].value.isNotEmpty &&
                  rows![index + 1].value.isNotEmpty)
                UIHelper.verticalSpace(10.h),
            ],
          ?child,
        ],
      ),
    );
  }
}

/// One label and value in a [SupplierPayableDetailSection]; [emphasize]
/// shows the value in orange.
class SupplierPayableDetailRow {
  final String label;
  final String value;
  final bool emphasize;

  const SupplierPayableDetailRow(
    this.label,
    this.value, {
    this.emphasize = false,
  });
}

/// A [SupplierPayableDetailRow] laid out: the label on the left, the value
/// on the right.
class SupplierPayableInfoRow extends StatelessWidget {
  final SupplierPayableDetailRow row;

  const SupplierPayableInfoRow({super.key, required this.row});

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
              color: row.emphasize
                  ? primaryOrange
                  : AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}
