import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../model/supplier_listing_model.dart';

/// The listing request's status colour, guessed from its status and label.
Color supplierListingDetailStatusColor(
  BuildContext context,
  SupplierListingModel listing,
) {
  final key = '${listing.status}_${listing.statusLabel}'.toLowerCase();
  if (key.contains('review') || key.contains('submitted')) return infoBlue;
  if (key.contains('approved') || key.contains('active')) {
    return successGreen;
  }
  if (key.contains('reject') || key.contains('failed')) return errorRed;
  return AppColorsTheme.textMutedColor(context);
}

/// The status pill in the listing request header (its label, else
/// "Draft").
class SupplierListingStatusBadge extends StatelessWidget {
  final SupplierListingModel listing;

  const SupplierListingStatusBadge({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    final statusColor = supplierListingDetailStatusColor(context, listing);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: statusColor.withValues(alpha: 0.40)),
      ),
      child: Text(
        listing.statusLabel.isEmpty ? 'draft'.tr : listing.statusLabel,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: statusColor,
        ),
      ),
    );
  }
}
