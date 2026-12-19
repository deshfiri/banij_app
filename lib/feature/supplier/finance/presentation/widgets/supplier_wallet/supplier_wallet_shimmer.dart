import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Placeholder while the wallet loads.
class SupplierWalletShimmer extends StatelessWidget {
  const SupplierWalletShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 28.h),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Container(
          height: 210.h,
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(22.r),
          ),
        ),
        UIHelper.verticalSpace(14.h),
        Container(
          height: 100.h,
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
      ],
    );
  }
}
