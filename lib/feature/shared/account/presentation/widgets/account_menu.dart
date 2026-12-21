import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common_widget/hero_page_header.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../dashboard/presentation/widgets/custom_bottom_nav_bar.dart';
import '../../../dashboard/presentation/widgets/quick_access_section_widget.dart';

/// One row of an [AccountMenuGroup].
class AccountMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  const AccountMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });
}

/// Settings-style group: the dashboard's section header (orange bar +
/// title), then the rows in a strip card ([AccentStripCard]) with dividers
/// between them (icon circle, title, subtitle, chevron).
class AccountMenuGroup extends StatelessWidget {
  final String? title;
  final List<AccountMenuItem> items;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const AccountMenuGroup({super.key, this.title, required this.items, this.accentColor = primaryOrange});

  static const double _radius = 18;

  @override
  Widget build(BuildContext context) {
    final border = AppColorsTheme.borderColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          DashboardSectionHeader(title: title!),
          UIHelper.verticalSpace(10.h),
        ],
        AccentStripCard(
          accentColor: accentColor,
          radius: _radius,
          padding: EdgeInsets.zero,
          // Row ripples stay inside the card's rounded corners.
          child: ClipRRect(
            borderRadius: BorderRadius.circular((_radius - 1).r),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) Divider(height: 1, thickness: 1, indent: 64.w, color: border),
                    _AccountMenuTile(item: items[i]),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountMenuTile extends StatelessWidget {
  final AccountMenuItem item;

  const _AccountMenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final accent = item.isDanger ? errorRed : primaryOrange;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        item.onTap();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, size: 19.sp, color: accent),
            ),
            UIHelper.horizontalSpace(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: item.isDanger ? errorRed : AppColorsTheme.textMainColor(context),
                    ),
                  ),
                  UIHelper.verticalSpace(2.h),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.sp, height: 1.3, color: AppColorsTheme.textMutedColor(context)),
                  ),
                ],
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.sp,
              color: item.isDanger ? errorRed : AppColorsTheme.textMutedColor(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scrollable, tablet-centred page body that leaves room at the bottom
/// (for the bottom navigation bar on the main Account page).
class AccountPageBody extends StatelessWidget {
  final Widget child;
  final double bottomPadding;

  const AccountPageBody({super.key, required this.child, this.bottomPadding = 100});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, bottomPadding.h + CustomBottomNavBar.contentClearance(context)),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: child,
        ),
      ),
    );
  }
}

/// Full screen for one Account section, opened from the Account list.
///
/// [builder] is re-run whenever [refresh] notifies, so the section keeps
/// showing the Account page's latest state (loading flags, switches, …).
class AccountSectionScreen extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Listenable refresh;
  final WidgetBuilder builder;

  /// Header's left button: back by default; set for e.g. a Home button.
  final IconData? leadingIcon;
  final String? leadingTooltip;
  final VoidCallback? onLeading;

  const AccountSectionScreen({
    super.key,
    required this.title,
    required this.refresh,
    required this.builder,
    this.subtitle,
    this.leadingIcon,
    this.leadingTooltip,
    this.onLeading,
  });

  static Future<void> open(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Listenable refresh,
    required WidgetBuilder builder,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccountSectionScreen(title: title, subtitle: subtitle, refresh: refresh, builder: builder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: title,
              subtitle: subtitle,
              leadingIcon: leadingIcon,
              leadingTooltip: leadingTooltip,
              onBack: onLeading,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: AccountPageBody(
                  bottomPadding: 28,
                  child: ListenableBuilder(listenable: refresh, builder: (context, _) => builder(context)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
