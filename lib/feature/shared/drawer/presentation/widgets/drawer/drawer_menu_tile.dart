import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Small uppercase section label ("OVERVIEW", "ACCOUNT").
class DrawerSectionLabel extends StatelessWidget {
  final String title;

  const DrawerSectionLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 8.h),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: Colors.white.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

enum DrawerTileStyle { normal, danger }

/// Drawer row styled for orange gradient drawer.
class DrawerMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isSelected;
  final DrawerTileStyle style;

  const DrawerMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
    this.style = DrawerTileStyle.normal,
  });

  @override
  Widget build(BuildContext context) {
    final isDanger = style == DrawerTileStyle.danger;
    final radius = BorderRadius.circular(14.r);

    final Color textColor;
    final Color iconColor;
    final Color iconBoxColor;
    final Color tileBgColor;

    if (isSelected) {
      textColor = primaryOrange;
      iconColor = primaryOrange;
      iconBoxColor = primaryOrange.withValues(alpha: 0.12);
      tileBgColor = Colors.white;
    } else if (isDanger) {
      textColor = Colors.white;
      iconColor = Colors.white;
      iconBoxColor = Colors.redAccent.withValues(alpha: 0.4);
      tileBgColor = Colors.redAccent.withValues(alpha: 0.25);
    } else {
      textColor = Colors.white;
      iconColor = Colors.white;
      iconBoxColor = Colors.white.withValues(alpha: 0.2);
      tileBgColor = Colors.transparent;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: tileBgColor,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10.r,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: iconBoxColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(icon, size: 18.sp, color: iconColor),
                ),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: isSelected || isDanger ? FontWeight.w900 : FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
                if (!isDanger)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18.sp,
                    color: isSelected ? primaryOrange : Colors.white.withValues(alpha: 0.8),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
