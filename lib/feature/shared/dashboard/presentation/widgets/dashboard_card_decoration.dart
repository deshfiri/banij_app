import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/color.dart';

/// Shared light/dark surface for dashboard cards (charts, quick access, banners).
class DashboardCardDecoration {
  DashboardCardDecoration._();

  /// Corner radius of the cards on the dashboard home (Quick Access,
  /// Spending overview).
  static const double homeRadius = 14;

  static BoxDecoration of(BuildContext context, {double radius = 20}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(radius.r),
      border: Border.all(
        color: isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.18),
        width: 1.w,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark ? Colors.black.withValues(alpha: 0.25) : primaryOrange.withValues(alpha: 0.06),
          blurRadius: 10.r,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  /// The dashboard's raised cards (home cards, the tabs' tool grids): a
  /// quieter hairline border and [homeShadow], so each card lifts clearly
  /// off the page.
  static BoxDecoration home(BuildContext context, {double radius = homeRadius}) {
    return BoxDecoration(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(radius.r),
      border: Border.all(color: homeBorderColor(context), width: 1.w),
      boxShadow: homeShadow(context),
    );
  }

  /// Hairline border of the home cards: a faint warm grey in light mode.
  static Color homeBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.10);
  }

  /// Layered elevation of the home cards: a tight contact shadow under the
  /// edge plus a soft, wide ambient one (slightly warm in light mode).
  static List<BoxShadow> homeShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return [
        BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 3.r, offset: Offset(0, 1.r)),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.55),
          blurRadius: 26.r,
          spreadRadius: -6.r,
          offset: Offset(0, 12.r),
        ),
      ];
    }
    return [
      BoxShadow(color: textMain.withValues(alpha: 0.06), blurRadius: 3.r, offset: Offset(0, 1.r)),
      BoxShadow(
        color: textMain.withValues(alpha: 0.10),
        blurRadius: 24.r,
        spreadRadius: -6.r,
        offset: Offset(0, 10.r),
      ),
      BoxShadow(
        color: primaryOrange.withValues(alpha: 0.10),
        blurRadius: 28.r,
        spreadRadius: -8.r,
        offset: Offset(0, 14.r),
      ),
    ];
  }
}
