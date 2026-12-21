import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';

/// One settings group: a strip card (see [AccentStripCard]) whose header has
/// a tinted icon, the title, a one-line description and, for groups that
/// save on their own, an "Applies instantly" badge.
class SettingsSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool appliesInstantly;
  final Widget child;

  /// Padding around [child]; zero lets it run to the card's edges.
  final EdgeInsetsGeometry? padding;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const SettingsSection({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.child,
    this.appliesInstantly = false,
    this.padding,
    this.accentColor = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    return AccentStripCard(
      accentColor: accentColor,
      radius: 18,
      padding: EdgeInsets.zero,
      // Content that runs to the edges is cut just inside the card's border.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(icon, size: 20.sp, color: color),
                  ),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                        UIHelper.verticalSpace(2.h),
                        Text(
                          subtitle,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5.sp, height: 1.3, color: AppColorsTheme.textMutedColor(context)),
                        ),
                      ],
                    ),
                  ),
                  if (appliesInstantly) ...[
                    UIHelper.horizontalSpace(8.w),
                    const _InstantBadge(),
                  ],
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context)),
            Padding(padding: padding ?? EdgeInsets.all(16.w), child: child),
          ],
        ),
      ),
    );
  }
}

class _InstantBadge extends StatelessWidget {
  const _InstantBadge();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Changes here are saved as soon as you make them.'.tr,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: successGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: successGreen.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, size: 12.sp, color: successGreen),
            UIHelper.horizontalSpace(2.w),
            Text(
              'Instant'.tr,
              style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w800, color: successGreen),
            ),
          ],
        ),
      ),
    );
  }
}

/// A section the header's jump chips can scroll to.
class SettingsAnchor {
  final String label;
  final IconData icon;
  final GlobalKey key = GlobalKey();

  SettingsAnchor(this.label, this.icon);

  void reveal() {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }
}

/// Jump chips for the hero header (white on the brand gradient).
class SettingsSectionNav extends StatelessWidget {
  final List<SettingsAnchor> anchors;

  const SettingsSectionNav({super.key, required this.anchors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: anchors.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final anchor = anchors[i];
          return Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.28))),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: anchor.reveal,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(anchor.icon, size: 15, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      anchor.label,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
