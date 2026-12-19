import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Account setup step 5: the review status badge and message. Coloured by
/// the server's [tone]: amber while waiting, green when approved, red when
/// something needs fixing, blue for information.
class ApprovalStatusCardWidget extends StatelessWidget {
  final String badgeLabel;
  final String message;

  /// `success`, `danger` / `error`, `info`, anything else = waiting.
  final String? tone;

  const ApprovalStatusCardWidget({
    super.key,
    required this.badgeLabel,
    required this.message,
    this.tone,
  });

  static (Color, IconData) _style(String? tone) {
    switch (tone?.toLowerCase()) {
      case 'success' || 'positive' || 'green':
        return (successGreen, Icons.verified_rounded);
      case 'danger' || 'error' || 'negative' || 'red':
        return (errorRed, Icons.error_outline_rounded);
      case 'info' || 'neutral' || 'blue':
        return (infoBlue, Icons.info_outline_rounded);
      default:
        return (warningYellow, Icons.hourglass_top_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (color, icon) = _style(tone);

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: DashboardCardDecoration.of(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Approval Status'.tr,
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.18 : 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: color.withValues(alpha: 0.35), width: 1.w),
                  ),
                  child: Text(
                    badgeLabel.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: isDark ? AppColorsTheme.innerCardBg(context) : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: color.withValues(alpha: 0.25), width: 1.w),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(color: color.withValues(alpha: isDark ? 0.18 : 0.12), shape: BoxShape.circle),
                  child: Icon(icon, size: 22.sp, color: color),
                ),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorsTheme.textMainColor(context),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
