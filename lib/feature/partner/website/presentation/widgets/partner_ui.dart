import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';

/// Shared building blocks for the partner website screens.
abstract final class PartnerUi {
  static String date(DateTime? value) => value == null ? '—' : DateFormat('dd MMM yyyy').format(value.toLocal());

  static String dateTime(DateTime? value) =>
      value == null ? '—' : DateFormat('dd MMM yyyy, h:mm a').format(value.toLocal());

  /// Status colour: green for good, amber for waiting, blue for in
  /// progress/maintenance, red for problems, grey otherwise.
  static Color tone(String status) {
    final s = status.toLowerCase();
    if (RegExp('suspend|fail|error|expired|closed|disabled|overdue|unhealthy|disconnect').hasMatch(s)) return errorRed;
    if (RegExp('maintenance|development|progress|connection_pending|syncing|queued').hasMatch(s)) return infoBlue;
    if (RegExp('pending|selected|due|grace|low_wallet|renewal|unpaid|waiting').hasMatch(s)) return warningYellow;
    if (RegExp('active|published|healthy|paid|synchron|live|connected|ok').hasMatch(s)) return successGreen;
    return const Color(0xFF64748B);
  }

  /// Yes/no confirmation; true when confirmed.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Text(
          title,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
        ),
        content: Text(
          message,
          style: TextStyle(fontSize: 13.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'.tr, style: TextStyle(color: AppColorsTheme.textMainColor(context))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: destructive ? errorRed : primaryOrange),
            child: Text(confirmLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return result == true;
  }

  /// Asks for an optional message for visitors before turning maintenance
  /// on; null when cancelled.
  static Future<String?> askMaintenanceMessage(BuildContext context) {
    final input = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Text(
          'Turn on maintenance?'.tr,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
        ),
        content: TextField(
          controller: input,
          maxLines: 3,
          maxLength: 255,
          decoration: InputDecoration(hintText: 'Message for visitors (optional)'.tr),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text('Cancel'.tr)),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, input.text),
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
            child: Text('Turn on'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ).whenComplete(input.dispose);
  }
}

/// The app's section header (orange bar + title) with room above it, for
/// stacking sections in a partner website screen.
class PartnerSectionHeader extends StatelessWidget {
  final String title;
  final bool first;

  const PartnerSectionHeader({super.key, required this.title, this.first = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 24.h, bottom: 12.h),
      child: DashboardSectionHeader(title: title),
    );
  }
}

/// Card with a title row (and optional trailing widget) above its content,
/// in the cart's look (see [AccentStripCard]). Without a [title] (under a
/// section header that already names it) the card shows only its content.
class PartnerSectionCard extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const PartnerSectionCard({
    super.key,
    this.title,
    this.icon,
    this.trailing,
    required this.child,
    this.accentColor = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AccentStripCard(
        accentColor: accentColor,
        radius: 18,
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18.sp, color: primaryOrange),
                    UIHelper.horizontalSpace(8.w),
                  ],
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              UIHelper.verticalSpace(12.h),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Small tinted status pill ("● Active").
class PartnerStatusChip extends StatelessWidget {
  final String label;

  /// Status word used for the colour; [label] when null.
  final String? status;
  final IconData? icon;

  const PartnerStatusChip({super.key, required this.label, this.status, this.icon});

  @override
  Widget build(BuildContext context) {
    final color = PartnerUi.tone(status ?? label);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      // In a narrow spot (a Wrap beside a price) the label shortens with
      // "…"; where the width is unbounded (a title row's trailing slot) it
      // keeps its natural size.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final text = Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: color),
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon ?? Icons.circle, size: icon == null ? 6.sp : 11.sp, color: color),
              UIHelper.horizontalSpace(4.w),
              if (constraints.hasBoundedWidth) Flexible(child: text) else text,
            ],
          );
        },
      ),
    );
  }
}

/// "Label" over "value", for detail rows.
class PartnerLabelValue extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const PartnerLabelValue({super.key, required this.label, required this.value, this.mono = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
        UIHelper.verticalSpace(2.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            fontFamily: mono ? 'monospace' : null,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
      ],
    );
  }
}

/// Muted one-line message inside a card ("Nothing is owed on this website.").
class PartnerEmptyLine extends StatelessWidget {
  final String text;

  const PartnerEmptyLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)));
}

/// Small button used for card actions (Pay, Renew, Sync now…), with its own
/// spinner while [busy].
class PartnerActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool busy;
  final bool filled;
  final VoidCallback? onPressed;

  const PartnerActionButton({
    super.key,
    required this.label,
    this.icon,
    this.busy = false,
    this.filled = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final child = busy
        ? SizedBox.square(
            dimension: 16.sp,
            child: CircularProgressIndicator(strokeWidth: 2, color: filled ? Colors.white : primaryOrange),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 15.sp), UIHelper.horizontalSpace(4.w)],
              Text(label, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800)),
            ],
          );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r));
    final padding = EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h);
    final onTap = busy ? null : onPressed;
    return filled
        ? ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              disabledBackgroundColor: primaryOrange.withValues(alpha: 0.5),
              disabledForegroundColor: Colors.white,
              elevation: 0,
              padding: padding,
              minimumSize: Size(0, 38.h),
              shape: shape,
            ),
            child: child,
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryOrange,
              side: BorderSide(color: primaryOrange.withValues(alpha: onTap == null ? 0.3 : 0.6)),
              padding: padding,
              minimumSize: Size(0, 38.h),
              shape: shape,
            ),
            child: child,
          );
  }
}

/// Full-screen error with a retry button.
class PartnerErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const PartnerErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40.sp, color: errorRed),
            UIHelper.verticalSpace(10.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
            ),
            UIHelper.verticalSpace(12.h),
            PartnerActionButton(label: 'retry'.tr, icon: Icons.refresh_rounded, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
