import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_order_models.dart';

/// A returnable line's name, variant and limit with − / + to choose how many go back (0 to its max).
class ReturnLineStepper extends StatelessWidget {
  final ReturnableLine line;
  final int value;
  final ValueChanged<int> onChanged;

  const ReturnLineStepper({super.key, required this.line, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 6.w, 8.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  [if (line.variant != null) line.variant!, '${'Up to'.tr} ${line.max}'].join(' · '),
                  style: TextStyle(fontSize: 11.sp, color: muted),
                ),
              ],
            ),
          ),
          _StepButton(icon: Icons.remove_rounded, onTap: value > 0 ? () => onChanged(value - 1) : null),
          SizedBox(
            width: 32.w,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                color: value > 0 ? primaryOrange : AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          _StepButton(icon: Icons.add_rounded, onTap: value < line.max ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled
          ? primaryOrange.withValues(alpha: 0.12)
          : AppColorsTheme.borderColor(context).withValues(alpha: 0.4),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(6.w),
          child: Icon(icon, size: 18.sp, color: enabled ? primaryOrange : AppColorsTheme.textMutedColor(context)),
        ),
      ),
    );
  }
}
