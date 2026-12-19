import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../model/partner_website_models.dart';
import 'partner_ui.dart';

/// One product on a website: image, name, SKU, status and sync, price (with
/// the promotion when it applies), placement, and Publish / Edit / Remove.
class WebsiteProductCard extends StatelessWidget {
  final WebsiteProduct product;
  final bool busy;

  /// Publishing is blocked by the package limit (only for products not yet on sale).
  final bool publishBlocked;
  final VoidCallback onTogglePublished;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const WebsiteProductCard({
    super.key,
    required this.product,
    required this.busy,
    required this.publishBlocked,
    required this.onTogglePublished,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final main = AppColorsTheme.textMainColor(context);
    final placement = [
      product.category?.name ?? 'No category'.tr,
      '${'Order'.tr} ${product.displayOrder}',
    ].join(' · ');

    return Stack(
      children: [
        Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.fromLTRB(18.w, 14.h, 14.w, 14.h),
          decoration: DashboardCardDecoration.of(context, radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 76.w,
                    height: 76.w,
                    decoration: BoxDecoration(
                      color: primaryOrange.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(13.r),
                      border: Border.all(
                        color: primaryOrange.withValues(alpha: 0.18),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: _Thumb(url: product.imageUrl),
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
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                            color: main,
                          ),
                        ),
                        if (product.sku.isNotEmpty) ...[
                          UIHelper.verticalSpace(2.h),
                          Text(
                            product.sku,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: muted,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                        UIHelper.verticalSpace(6.h),
                        Wrap(
                          spacing: 6.w,
                          runSpacing: 4.h,
                          children: [
                            PartnerStatusChip(
                              label: product.statusLabel,
                              status: product.status,
                              icon: product.isPublished
                                  ? Icons.check_circle_outline_rounded
                                  : null,
                            ),
                            if (product.syncLabel != null)
                              PartnerStatusChip(
                                label: product.syncLabel!,
                                status: product.syncStatus,
                                icon: Icons.sync_rounded,
                              ),
                            if (product.isFeatured)
                              PartnerStatusChip(
                                label: 'Featured'.tr,
                                status: 'published',
                                icon: Icons.star_rounded,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  _Price(product: product),
                ],
              ),
              if (product.syncError != null) ...[
                UIHelper.verticalSpace(8.h),
                Text(
                  product.syncError!,
                  style: TextStyle(fontSize: 11.sp, color: errorRed),
                ),
              ],
              UIHelper.verticalSpace(10.h),
              Container(
                padding: EdgeInsets.only(top: 10.h),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColorsTheme.borderColor(context)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 14.sp,
                          color: muted,
                        ),
                        UIHelper.horizontalSpace(4.w),
                        Expanded(
                          child: Text(
                            placement,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5.sp, color: muted),
                          ),
                        ),
                      ],
                    ),
                    UIHelper.verticalSpace(8.h),
                    Row(
                      children: [
                        Expanded(
                          child: PartnerActionButton(
                            label:
                                (product.isPublished ? 'Unpublish' : 'Publish')
                                    .tr,
                            filled: !product.isPublished,
                            busy: busy,
                            onPressed: !product.isPublished && publishBlocked
                                ? null
                                : onTogglePublished,
                          ),
                        ),
                        UIHelper.horizontalSpace(6.w),
                        PartnerActionButton(
                          label: 'Edit'.tr,
                          icon: Icons.edit_outlined,
                          onPressed: busy ? null : onEdit,
                        ),
                        PopupMenuButton<String>(
                          enabled: !busy,
                          icon: Icon(Icons.more_vert_rounded, color: muted),
                          onSelected: (_) => onRemove(),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'remove',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delete_outline_rounded,
                                    color: errorRed,
                                  ),
                                  UIHelper.horizontalSpace(8.w),
                                  Text(
                                    'Stop selling'.tr,
                                    style: const TextStyle(color: errorRed),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          top: 18.h,
          bottom: 30.h,
          child: Container(
            width: 5.w,
            decoration: BoxDecoration(
              color: primaryOrange,
              borderRadius: BorderRadius.horizontal(
                right: Radius.circular(5.r),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Price extends StatelessWidget {
  final WebsiteProduct product;

  const _Price({required this.product});

  @override
  Widget build(BuildContext context) {
    final promo = product.promotionApplies ? product.promotionalPrice : null;
    final price = product.price;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          (promo ?? price)?.display ?? 'No price'.tr,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w900,
            color: promo != null
                ? primaryOrange
                : AppColorsTheme.textMainColor(context),
          ),
        ),
        if (promo != null && price != null)
          Text(
            price.display,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColorsTheme.textMutedColor(context),
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  final String? url;

  const _Thumb({this.url});

  @override
  Widget build(BuildContext context) {
    final size = 64.w;
    final placeholder = Container(
      width: size,
      height: size,
      color: AppColorsTheme.innerCardBg(context),
      child: Icon(
        Icons.image_outlined,
        color: AppColorsTheme.textMutedColor(context),
        size: 22.sp,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: url == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
