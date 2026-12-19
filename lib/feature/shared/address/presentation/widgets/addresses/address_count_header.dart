import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_widget/accent_bar_card.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// "Saved addresses · N" heading above the list.
class AddressCountHeader extends StatelessWidget {
  final int count;

  const AddressCountHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 17.h,
          decoration: BoxDecoration(
            color: primaryOrange,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        Text(
          'Saved addresses',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w900,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        CountPill(label: '$count'),
      ],
    );
  }
}
