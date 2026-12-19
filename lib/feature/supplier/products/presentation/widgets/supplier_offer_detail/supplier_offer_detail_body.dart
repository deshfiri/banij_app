import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_offer_model.dart';
import 'supplier_offer_date.dart';
import 'supplier_offer_detail_section.dart';
import 'supplier_offer_price_card.dart';
import 'supplier_offer_rate_history.dart';

/// A loaded offer: the price card, then its product, supply and listing
/// details and, when it has any, its rate history.
class SupplierOfferDetailBody extends StatelessWidget {
  final SupplierOfferModel offer;

  const SupplierOfferDetailBody({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        SupplierOfferPriceCard(offer: offer),
        UIHelper.verticalSpace(14.h),
        SupplierOfferDetailSection(
          title: 'supplier_offer_product_details'.tr,
          icon: Icons.inventory_2_outlined,
          rows: [
            SupplierOfferDetailRow('supplier_offer_bpc'.tr, offer.bpc),
            SupplierOfferDetailRow(
              'supplier_offer_variant'.tr,
              offer.variantLabel,
            ),
            SupplierOfferDetailRow('supplier_offer_sku'.tr, offer.variantSku),
            SupplierOfferDetailRow(
              'supplier_offer_reference'.tr,
              offer.reference,
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        SupplierOfferDetailSection(
          title: 'supplier_offer_supply_details'.tr,
          icon: Icons.local_shipping_outlined,
          rows: [
            SupplierOfferDetailRow(
              'supplier_offer_supply_mode'.tr,
              offer.supplyModeLabel,
            ),
            SupplierOfferDetailRow(
              'supplier_offer_available_quantity'.tr,
              offer.availableQuantity.toString(),
            ),
            SupplierOfferDetailRow(
              'supplier_offer_fulfilment_capacity'.tr,
              offer.fulfilmentCapacity.toString(),
            ),
            SupplierOfferDetailRow(
              'supplier_offer_lead_time'.tr,
              'supplier_offer_days'.trParams({
                'count': offer.leadTimeDays.toString(),
              }),
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        SupplierOfferDetailSection(
          title: 'supplier_offer_listing_details'.tr,
          icon: Icons.info_outline_rounded,
          rows: [
            SupplierOfferDetailRow(
              'supplier_offer_origin'.tr,
              offer.originLabel,
            ),
            SupplierOfferDetailRow(
              'supplier_offer_last_updated'.tr,
              supplierOfferDate(offer.updatedAt),
            ),
          ],
        ),
        if (offer.rateHistory.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          SupplierOfferRateHistory(offer: offer),
        ],
      ],
    );
  }
}
