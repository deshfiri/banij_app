import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../partner_website/presentation/widgets/partner_ui.dart';

/// A friendly message where data would be: an icon in a tinted circle, a
/// title, a line of help and an optional button. Used for an empty list, no
/// matches, and a customer with no orders or no details. [compact] fits it
/// inside a card.
class CustomerPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool compact;

  const CustomerPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final circle = compact ? 56.w : 76.w;
    return Padding(
      padding: compact ? EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w) : EdgeInsets.fromLTRB(32.w, 60.h, 32.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circle,
            height: circle,
            decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, size: compact ? 26.sp : 34.sp, color: primaryOrange),
          ),
          UIHelper.verticalSpace(compact ? 12.h : 16.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 14.5.sp : 16.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
          ),
          if (actionLabel != null && onAction != null) ...[
            UIHelper.verticalSpace(14.h),
            PartnerActionButton(label: actionLabel!, icon: actionIcon, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
