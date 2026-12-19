import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_offer_model.dart';
import 'supplier_offer_date.dart';

/// The offer's past rates, each with the date it took effect.
class SupplierOfferRateHistory extends StatelessWidget {
  final SupplierOfferModel offer;

  const SupplierOfferRateHistory({super.key, required this.offer});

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
              Icon(Icons.show_chart_rounded, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Text(
                'supplier_offer_rate_history'.tr,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          for (var index = 0; index < offer.rateHistory.length; index++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    supplierOfferDate(offer.rateHistory[index].effectiveAt),
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
                Text(
                  offer.rateHistory[index].rate,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ],
            ),
            if (index < offer.rateHistory.length - 1)
              UIHelper.verticalSpace(10.h),
          ],
        ],
      ),
    );
  }
}
