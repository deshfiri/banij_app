import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../model/content_product_model.dart';

/// The product's picture as the top sheet of a small pile, for the content
/// behind it, with how much is new and how much there is in all on it.
class ContentProductImage extends StatelessWidget {
  static const double _size = 108;

  /// How far each sheet behind shows above the one in front.
  static const double _peek = 5;

  final ContentProductModel product;

  const ContentProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);

    return SizedBox(
      width: _size.w,
      height: (_size + _peek * 2).w,
      child: Stack(
        children: [
          _sheet(context, inset: 18, top: 0, alpha: 0.18),
          _sheet(context, inset: 9, top: _peek, alpha: 0.36),
          Positioned.fill(
            top: (_peek * 2).w,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: AppColorsTheme.innerCardBg(context), borderRadius: radius),
              // The hairline goes over the picture, so a white one keeps its edge.
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: Colors.black.withValues(alpha: 0.07)),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Picture(source: product.image),
                  if (product.newCount > 0)
                    Positioned(top: 7.w, left: 7.w, child: _NewBadge(count: product.newCount)),
                  Positioned(right: 7.w, bottom: 7.w, child: _TotalBadge(count: product.total)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The top edge of a sheet behind the picture.
  Widget _sheet(BuildContext context, {required double inset, required double top, required double alpha}) {
    return Positioned(
      top: top.w,
      left: inset.w,
      right: inset.w,
      height: 30.w,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(primaryOrange.withValues(alpha: alpha), AppColorsTheme.cardBg(context)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
        ),
      ),
    );
  }
}

/// The picture itself, or an icon while it loads and when there is none.
class _Picture extends StatelessWidget {
  final String? source;

  const _Picture({required this.source});

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: primaryOrange.withValues(alpha: 0.10),
      child: Icon(Icons.inventory_2_outlined, color: primaryOrange, size: 32.sp),
    );
    final source = this.source;

    if (source == null || source.isEmpty) return placeholder;
    if (source.startsWith('assets/')) {
      return Image.asset(source, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder);
    }
    return CachedNetworkImage(
      imageUrl: source,
      fit: BoxFit.cover,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );
  }
}

/// "3 new", in solid blue so it reads on any picture.
class _NewBadge extends StatelessWidget {
  final int count;

  const _NewBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
      decoration: BoxDecoration(color: infoBlue, borderRadius: BorderRadius.circular(20.r)),
      child: Text(
        '@count new'.trParams({'count': '$count'}),
        style: TextStyle(fontSize: 10.sp, height: 1.3, fontWeight: FontWeight.w800, color: Colors.white),
      ),
    );
  }
}

/// How much content there is in all.
class _TotalBadge extends StatelessWidget {
  final int count;

  const _TotalBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${'Total'.tr} $count',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.perm_media_outlined, size: 11.sp, color: Colors.white),
            UIHelper.horizontalSpace(4.w),
            Text(
              '$count',
              style: TextStyle(fontSize: 10.5.sp, height: 1.25, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
