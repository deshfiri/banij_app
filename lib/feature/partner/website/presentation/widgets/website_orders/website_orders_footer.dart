import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Below the last order: a spinner while [isLoadingMore], room to scroll
/// on while [hasMore], else "You have reached the end of the list.".
class WebsiteOrdersFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasMore;

  const WebsiteOrdersFooter({super.key, required this.isLoadingMore, required this.hasMore});

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const Center(child: CircularProgressIndicator(color: primaryOrange, strokeWidth: 2.5)),
      );
    }
    if (hasMore) return UIHelper.verticalSpace(40.h);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Center(
        child: Text(
          'You have reached the end of the list.'.tr,
          style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context)),
        ),
      ),
    );
  }
}
