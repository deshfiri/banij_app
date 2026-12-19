import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_model.dart';
import 'supplier_listing_card_decoration.dart';
import 'supplier_listing_variant_placeholder.dart';
import 'supplier_listing_variant_tile.dart';

/// A listing request not under review: its variations and, for a draft,
/// the Submit for review and Archive draft buttons.
class SupplierListingDraftBody extends StatelessWidget {
  final SupplierListingModel listing;
  final VoidCallback onSubmit;
  final VoidCallback onArchive;
  final bool isDraft;

  const SupplierListingDraftBody({
    super.key,
    required this.listing,
    required this.onSubmit,
    required this.onArchive,
    required this.isDraft,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: supplierListingDetailCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'supplier_listing_variations'.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              if (listing.items.isEmpty)
                const SupplierListingVariantPlaceholder()
              else
                for (final variant in listing.items)
                  _DraftVariantTile(variant: variant),
            ],
          ),
        ),
        if (isDraft) ...[
          UIHelper.verticalSpace(18.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryOrange,
                    foregroundColor: Colors.white,
                    minimumSize: Size.fromHeight(48.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'submit_for_review'.tr,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: onArchive,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorsTheme.textMainColor(context),
                    minimumSize: Size.fromHeight(48.h),
                    side: BorderSide(
                      color: AppColorsTheme.borderColor(context),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Archive draft'.tr,
                    style: const TextStyle(fontWeight: FontWeight.w800),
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

/// A variation of a request not under review, with a yellow pill.
class _DraftVariantTile extends StatelessWidget {
  final SupplierListingVariantModel variant;

  const _DraftVariantTile({required this.variant});

  @override
  Widget build(BuildContext context) {
    return SupplierListingVariantTile(
      variant: variant,
      statusColor: warningYellow,
    );
  }
}
