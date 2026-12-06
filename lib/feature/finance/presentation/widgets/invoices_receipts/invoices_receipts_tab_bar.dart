import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';

/// The Invoices / Payment Receipts switch: a pill track with the open tab
/// filled orange.
class InvoicesReceiptsTabBar extends StatelessWidget {
  final TabController controller;

  const InvoicesReceiptsTabBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        height: 38.h,
        decoration: BoxDecoration(
          color: AppColorsTheme.innerCardBg(context),
          borderRadius: BorderRadius.circular(19.r),
        ),
        child: TabBar(
          controller: controller,
          dividerColor: Colors.transparent,
          indicatorColor: Colors.transparent,
          indicator: BoxDecoration(
            color: primaryOrange,
            borderRadius: BorderRadius.circular(17.r),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: Colors.white,
          unselectedLabelColor: AppColorsTheme.textMutedColor(context),
          labelStyle: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w600,
          ),
          tabs: [
            Tab(text: 'Invoices'.tr),
            Tab(text: 'Payment Receipts'.tr),
          ],
        ),
      ),
    );
  }
}
