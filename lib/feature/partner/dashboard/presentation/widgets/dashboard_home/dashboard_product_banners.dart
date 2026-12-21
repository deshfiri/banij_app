import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../constants/image_const.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../products_screen.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';

/// The catalogue and the partner's own products as two image banners, with
/// an orange and a slate strip down their left sides.
class DashboardProductBanners extends StatelessWidget {
  const DashboardProductBanners({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardSectionHeader(title: 'hub_products'.tr),
          UIHelper.verticalSpace(5.h),
          Row(
            children: [
              Expanded(
                child: _ProductBanner(
                  imagePath: productsImage,
                  label: 'dash_view_products'.tr,
                  onTap: () => ProductsScreen.open(context, 'hub_products'.tr, isCatalog: true),
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: _ProductBanner(
                  imagePath: myProductsImage,
                  label: 'dash_view_my_products'.tr,
                  accentColor: AccentStripCard.neutralOf(context),
                  onTap: () => ProductsScreen.open(context, 'hub_my_products'.tr, isCatalog: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductBanner extends StatelessWidget {
  final String imagePath;
  final String label;
  final VoidCallback onTap;

  /// Colour of the strip down the banner's left side.
  final Color accentColor;

  const _ProductBanner({
    required this.imagePath,
    required this.label,
    required this.onTap,
    this.accentColor = primaryOrange,
  });

  /// The banner artwork's own proportions.
  static const double _aspectRatio = 1059 / 594;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(DashboardCardDecoration.homeRadius.r);

    return AspectRatio(
      aspectRatio: _aspectRatio,
      child: AccentStripCard(
        accentColor: accentColor,
        radius: DashboardCardDecoration.homeRadius,
        padding: EdgeInsets.zero,
        // The artwork is cut just inside the card's border.
        child: ClipRRect(
          borderRadius: BorderRadius.circular((DashboardCardDecoration.homeRadius - 1).r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imagePath, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
              Positioned(
                left: 8.w,
                right: 8.w,
                bottom: 8.w,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: primaryOrange,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: primaryOrange.withValues(alpha: 0.35),
                            blurRadius: 6.r,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          UIHelper.horizontalSpace(4.w),
                          Icon(Icons.arrow_forward_rounded, size: 12.sp, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap, borderRadius: radius),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
