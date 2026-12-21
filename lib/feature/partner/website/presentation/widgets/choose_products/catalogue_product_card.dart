import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/partner_website_models.dart';
import '../../controllers/choose_products_controller.dart';
import '../partner_ui.dart';

/// One dropshipping catalogue product on Choose products: image, name, SKU
/// and category, prices, and Add (or where it stands once added).
class CatalogueProductCard extends StatelessWidget {
  final DropshippingProduct product;
  final ChooseState state;
  final VoidCallback onAdd;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const CatalogueProductCard({
    super.key,
    required this.product,
    required this.state,
    required this.onAdd,
    this.accentColor = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final range = [product.minimumPrice?.display, product.maximumPrice?.display].whereType<String>().join(' – ');
    final size = 60.w;
    final placeholder = Container(
      width: size,
      height: size,
      color: AppColorsTheme.innerCardBg(context),
      child: Icon(Icons.image_outlined, color: muted),
    );

    return AccentStripCard(
      accentColor: accentColor,
      radius: 16,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: product.imageUrl == null
                ? placeholder
                : CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => placeholder,
                    errorWidget: (_, _, _) => placeholder,
                  ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  [product.sku, product.category].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: muted),
                ),
                if (product.suggestedPrice != null) ...[
                  UIHelper.verticalSpace(4.h),
                  Text(
                    '${'Suggested'.tr} ${product.suggestedPrice!.display}',
                    style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800, color: primaryOrange),
                  ),
                ],
                if (range.isNotEmpty)
                  Text(
                    range,
                    style: TextStyle(fontSize: 10.5.sp, color: muted),
                  ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          switch (state) {
            ChooseState.added => PartnerStatusChip(
              label: 'Added'.tr,
              status: 'published',
              icon: Icons.check_circle_outline_rounded,
            ),
            ChooseState.alreadySelected => PartnerStatusChip(
              label: 'On your website'.tr,
              status: 'active',
              icon: Icons.storefront_outlined,
            ),
            _ => PartnerActionButton(
              label: 'Add'.tr,
              icon: Icons.add_rounded,
              filled: true,
              busy: state == ChooseState.adding,
              onPressed: onAdd,
            ),
          },
        ],
      ),
    );
  }
}
