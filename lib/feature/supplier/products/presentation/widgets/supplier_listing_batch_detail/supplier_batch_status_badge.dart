import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../model/supplier_listing_batch_model.dart';

/// The batch's status colour: the API's tone, else one guessed from the
/// status itself.
Color supplierBatchStatusColor(
  BuildContext context,
  SupplierListingBatchModel batch,
) {
  switch (batch.statusTone.toLowerCase()) {
    case 'success':
      return successGreen;
    case 'info':
      return infoBlue;
    case 'warning':
      return warningYellow;
    case 'danger':
    case 'error':
      return errorRed;
  }

  final key = batch.status.toLowerCase();
  if (key.contains('review')) return infoBlue;
  if (key.contains('approved') || key.contains('active')) {
    return successGreen;
  }
  if (key.contains('reject') || key.contains('failed')) {
    return errorRed;
  }
  return AppColorsTheme.textMutedColor(context);
}

/// The status pill in the batch header (the API label, else the raw
/// status).
class SupplierBatchStatusBadge extends StatelessWidget {
  final SupplierListingBatchModel batch;

  const SupplierBatchStatusBadge({super.key, required this.batch});

  @override
  Widget build(BuildContext context) {
    final statusColor = supplierBatchStatusColor(context, batch);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: statusColor.withValues(alpha: 0.40)),
      ),
      child: Text(
        batch.statusLabel.isEmpty ? batch.status : batch.statusLabel,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: statusColor,
        ),
      ),
    );
  }
}
