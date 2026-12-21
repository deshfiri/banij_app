import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_widget/hero_shell.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Leads the dashboard when the account's standing needs attention
/// (`standing.needs_attention`): what is wrong and, when the server names
/// one, the action that fixes it ("Renew your package").
class DashboardAttentionCard extends StatelessWidget {
  final String title;
  final String message;

  /// Standing tone or status; coloured like the hero's status pill.
  final String? tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  const DashboardAttentionCard({
    super.key,
    required this.title,
    required this.message,
    this.tone,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = HeroStatusPill.toneColor(tone);
    final hasAction = actionLabel != null && actionLabel!.trim().isNotEmpty && onAction != null;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: isDark ? 0.12 : 0.07), AppColorsTheme.cardBg(context)),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: color.withValues(alpha: isDark ? 0.4 : 0.35), width: 1.w),
        boxShadow: DashboardCardDecoration.homeShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color.withValues(alpha: isDark ? 0.22 : 0.15), shape: BoxShape.circle),
                child: Icon(Icons.priority_high_rounded, size: 20.sp, color: color),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(3.h),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.4,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasAction) ...[
            UIHelper.verticalSpace(12.h),
            SizedBox(
              height: 42.h,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        actionLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
                      ),
                    ),
                    UIHelper.horizontalSpace(6.w),
                    Icon(Icons.arrow_forward_rounded, size: 17.sp),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
