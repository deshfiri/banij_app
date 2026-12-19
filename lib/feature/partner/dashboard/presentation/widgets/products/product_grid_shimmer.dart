import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import 'product_grid_card.dart';

/// Loading placeholder shaped like the product grid and its cards.
class ProductGridShimmer extends StatelessWidget {
  final int crossAxisCount;

  const ProductGridShimmer({super.key, this.crossAxisCount = 2});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColorsTheme.shimmerBase(context),
      highlightColor: AppColorsTheme.shimmerHighlight(context),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          mainAxisExtent: ProductGridCard.extent,
        ),
        itemCount: 6,
        itemBuilder: (_, _) => const _CardSkeleton(),
      ),
    );
  }
}

/// Image block, text lines, price and button bar of one card.
class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: height,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6.r)),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: ProductGridCard.imageHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(DashboardCardDecoration.homeRadius.r),
          ),
        ),
        UIHelper.verticalSpace(12.h),
        bar(0.4, 9.h),
        UIHelper.verticalSpace(8.h),
        bar(0.9, 11.h),
        UIHelper.verticalSpace(6.h),
        bar(0.6, 11.h),
        const Spacer(),
        bar(0.5, 14.h),
        UIHelper.verticalSpace(10.h),
        bar(1, 32.h),
      ],
    );
  }
}
