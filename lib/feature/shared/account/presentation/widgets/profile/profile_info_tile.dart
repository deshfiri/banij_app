import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// One detail row: tinted icon, label, value (or "Not set") and an optional
/// badge on the right. A row with only a badge shows the badge as its value.
class ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? badge;

  /// Lines the value may take (an address needs more than one).
  final int maxLines;

  const ProfileInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);
    final hasValue = value != null && value!.trim().isNotEmpty;
    final badgeOnly = value == null && badge != null;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: isDark ? 0.16 : 0.1),
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(icon, size: 18.sp, color: primaryOrange),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: badgeOnly
                ? Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(fontSize: 11.sp, color: muted),
                      ),
                      UIHelper.verticalSpace(2.h),
                      Text(
                        hasValue ? value!.trim() : 'acc_not_set'.tr,
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: hasValue ? FontWeight.w700 : FontWeight.w400,
                          fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
                          color: hasValue ? AppColorsTheme.textMainColor(context) : muted,
                        ),
                      ),
                    ],
                  ),
          ),
          if (badge != null) ...[UIHelper.horizontalSpace(8.w), badge!],
        ],
      ),
    );
  }
}

/// Detail rows separated by hairlines that start after the icon column.
class ProfileInfoList extends StatelessWidget {
  final List<Widget> rows;

  const ProfileInfoList({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            Divider(
              height: 1,
              thickness: 1,
              indent: 50.w,
              color: AppColorsTheme.borderColor(context).withValues(alpha: 0.7),
            ),
          rows[i],
        ],
      ],
    );
  }
}
