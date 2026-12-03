import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../helpers/ui_helpers.dart';

class DashboardAnalyticsChartLayout extends StatelessWidget {
  final Widget paidCard;
  final Widget breakdownCard;

  const DashboardAnalyticsChartLayout({
    super.key,
    required this.paidCard,
    required this.breakdownCard,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: paidCard),
            UIHelper.horizontalSpace(12.w),
            Expanded(child: breakdownCard),
          ],
        ),
      ),
    );
  }
}
