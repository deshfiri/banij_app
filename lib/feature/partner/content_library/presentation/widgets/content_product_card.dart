import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../website/presentation/widgets/website_orders/order_ui.dart';
import '../../model/content_product_model.dart';
import 'content_library_ui.dart';
import 'content_product_image.dart';

/// One product of the content library: its picture (see
/// [ContentProductImage]) beside the name, BPC and latest release, over how
/// much there is of each kind it has.
class ContentProductCard extends StatelessWidget {
  final ContentProductModel product;

  /// The content type being shown, filled in the counts; null for all.
  final ContentType? selectedType;
  final VoidCallback onTap;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const ContentProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.selectedType,
    this.accentColor = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    return AccentStripCard(
      accentColor: accentColor,
      radius: 18,
      padding: EdgeInsets.fromLTRB(12.w, 10.w, 12.w, 12.w),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ContentProductImage(product: product),
              UIHelper.horizontalSpace(12.w),
              Expanded(child: _ProductDetails(product: product)),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              for (final type in product.types)
                _TypeCount(type: type, count: product.countOf(type), isSelected: type == selectedType),
            ],
          ),
        ],
      ),
    );
  }
}

/// Name and BPC over the latest release and the open arrow.
class _ProductDetails extends StatelessWidget {
  final ContentProductModel product;

  const _ProductDetails({required this.product});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5.sp,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
        UIHelper.verticalSpace(4.h),
        Text(
          product.bpc,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11.sp, fontFamily: 'monospace', color: muted),
        ),
        UIHelper.verticalSpace(8.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Latest release'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.sp, color: muted),
                  ),
                  UIHelper.verticalSpace(1.h),
                  OrderFact(
                    icon: Icons.schedule_rounded,
                    text: ContentLibraryUi.releaseDate(product.latestReleaseAt),
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ],
              ),
            ),
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.arrow_forward_rounded, size: 17.sp, color: primaryOrange),
            ),
          ],
        ),
      ],
    );
  }
}

/// "▶ 3 Videos" on a tinted pill; solid orange when it is the type being
/// shown.
class _TypeCount extends StatelessWidget {
  final ContentType type;
  final int count;
  final bool isSelected;

  const _TypeCount({required this.type, required this.count, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final main = isSelected ? Colors.white : AppColorsTheme.textMainColor(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isSelected ? primaryOrange : primaryOrange.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ContentLibraryUi.icon(type), size: 14.sp, color: isSelected ? Colors.white : primaryOrange),
          UIHelper.horizontalSpace(5.w),
          Text.rich(
            TextSpan(
              text: '$count ',
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w900, color: main),
              children: [
                TextSpan(
                  text: (count == 1 ? type.singular : type.label).tr,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
