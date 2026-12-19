import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/new_supplier_listing_controller.dart';
import 'supplier_new_listing_card.dart';
import 'supplier_new_listing_field.dart';

/// Variation [number] of the new listing form: label, reference, rate,
/// quantity, minimum, lead time, warranty and return conditions.
class SupplierNewListingVariationCard extends StatelessWidget {
  final int number;
  final NewSupplierListingVariation variation;

  const SupplierNewListingVariationCard({
    super.key,
    required this.number,
    required this.variation,
  });

  @override
  Widget build(BuildContext context) {
    return SupplierNewListingCard(
      title: '${'supplier_listing_variations'.tr} $number',
      children: [
        Row(
          children: [
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_variation_label'.tr,
                controller: variation.label,
                hint: 'supplier_listing_variation_label'.tr,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_reference'.tr,
                controller: variation.reference,
                hint: 'SKU / reference',
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: SupplierNewListingField(
                label: '${'supplier_listing_rate'.tr} *',
                controller: variation.rate,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierNewListingField(
                label: '${'supplier_listing_quantity'.tr} *',
                controller: variation.quantity,
                hint: '0',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_minimum'.tr,
                controller: variation.minimum,
                hint: 'Minimum quantity'.tr,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_lead_time'.tr,
                controller: variation.leadTime,
                hint: 'Days'.tr,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_warranty'.tr,
                controller: variation.warranty,
                hint: 'supplier_listing_warranty'.tr,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_returns'.tr,
                controller: variation.returnConditions,
                hint: 'supplier_listing_returns'.tr,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
