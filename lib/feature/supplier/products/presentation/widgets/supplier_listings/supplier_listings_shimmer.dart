import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Placeholder cards while the listing requests load.
class SupplierListingsShimmer extends StatelessWidget {
  const SupplierListingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
      itemBuilder: (_, _) => Container(
        height: 112.h,
        decoration: BoxDecoration(
          color: AppColorsTheme.innerCardBg(context),
          borderRadius: BorderRadius.circular(18.r),
        ),
      ),
    );
  }
}
