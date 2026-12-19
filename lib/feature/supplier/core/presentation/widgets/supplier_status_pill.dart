import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../helpers/ui_helpers.dart';

/// [ToneBadge]'s look (same tone colours and icons) for a label that may be
/// long: it shortens with an ellipsis instead of overflowing. [icon]
/// replaces the tone's icon (e.g. a supply-mode chip).
class SupplierStatusPill extends StatelessWidget {
  final String label;

  /// success, danger, warning, info or anything else (neutral).
  final String tone;
  final IconData? icon;

  const SupplierStatusPill({super.key, required this.label, required this.tone, this.icon});

  @override
  Widget build(BuildContext context) {
    final (color, toneIcon) = ToneBadge.styleFor(tone);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? toneIcon, size: 12.sp, color: color),
          UIHelper.horizontalSpace(4.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
