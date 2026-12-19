import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_model.dart';
import 'supplier_listing_card.dart';

/// The listing requests, one card each; tapping one calls [onOpen] with it.
class SupplierListingsList extends StatelessWidget {
  final List<SupplierListingModel> listings;
  final ValueChanged<SupplierListingModel> onOpen;

  const SupplierListingsList({
    super.key,
    required this.listings,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
      itemCount: listings.length,
      separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
      itemBuilder: (_, index) => SupplierListingCard(
        listing: listings[index],
        onTap: () => onOpen(listings[index]),
      ),
    );
  }
}
