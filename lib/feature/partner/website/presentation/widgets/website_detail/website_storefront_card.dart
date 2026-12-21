import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/partner_website_models.dart';
import '../partner_ui.dart';

/// "Storefront": connection health, last sync and address as aligned rows,
/// Sync now, then the maintenance switch (both only when `can.manage`).
class WebsiteStorefrontCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool syncing;
  final bool maintenanceBusy;
  final VoidCallback? onSync;
  final ValueChanged<bool>? onMaintenanceChanged;

  const WebsiteStorefrontCard({
    super.key,
    required this.website,
    required this.syncing,
    required this.maintenanceBusy,
    required this.onSync,
    required this.onMaintenanceChanged,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final main = AppColorsTheme.textMainColor(context);

    final divider = Divider(height: 1, color: AppColorsTheme.borderColor(context));

    return PartnerSectionCard(
      accentColor: AccentStripCard.accentAt(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoRow(
            icon: Icons.sync_alt_rounded,
            label: 'Connection'.tr,
            trailing: website.healthLabel == null
                ? Text('—', style: TextStyle(fontSize: 13.sp, color: muted))
                : PartnerStatusChip(label: website.healthLabel!, icon: Icons.check_circle_outline_rounded),
          ),
          divider,
          _InfoRow(icon: Icons.schedule_rounded, label: 'Last synchronised'.tr, value: PartnerUi.dateTime(website.lastSyncedAt)),
          divider,
          website.apiConnectedAt != null
              ? _InfoRow(icon: Icons.link_rounded, label: 'Connected since'.tr, value: PartnerUi.date(website.apiConnectedAt))
              : _InfoRow(icon: Icons.language_rounded, label: 'Address'.tr, value: website.host.isEmpty ? '—' : website.host),
          if (onSync != null) ...[
            UIHelper.verticalSpace(12.h),
            _TonalButton(label: 'Sync now'.tr, icon: Icons.sync_rounded, busy: syncing, onPressed: onSync!),
            UIHelper.verticalSpace(6.h),
            Text(
              'Pushes your catalogue and stock to the storefront. Once a minute.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5.sp, color: muted),
            ),
          ],
          if (onMaintenanceChanged != null) ...[
            UIHelper.verticalSpace(14.h),
            Container(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 6.w, 10.h),
              decoration: BoxDecoration(
                color: (website.inMaintenance ? infoBlue : AppColorsTheme.textMutedColor(context)).withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: website.inMaintenance ? infoBlue.withValues(alpha: 0.35) : AppColorsTheme.borderColor(context),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: infoBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(Icons.construction_rounded, size: 18.sp, color: infoBlue),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Maintenance mode'.tr, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: main)),
                        UIHelper.verticalSpace(2.h),
                        Text(
                          website.inMaintenance
                              ? (website.maintenanceMessage ?? 'Your storefront shows a maintenance page.'.tr)
                              : 'While on, visitors see a maintenance page instead of your storefront.'.tr,
                          style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: muted),
                        ),
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  maintenanceBusy
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: SizedBox.square(
                            dimension: 22.sp,
                            child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange),
                          ),
                        )
                      : Switch.adaptive(
                          value: website.inMaintenance,
                          activeTrackColor: primaryOrange,
                          onChanged: onMaintenanceChanged,
                        ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Icon, label on the left; value (or a chip) on the right.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;

  const _InfoRow({required this.icon, required this.label, this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        children: [
          Icon(icon, size: 17.sp, color: muted),
          UIHelper.horizontalSpace(10.w),
          Text(label, style: TextStyle(fontSize: 12.5.sp, color: muted)),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing ??
                  Text(
                    value ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width soft orange button, for a secondary action that should not
/// compete with Pay.
class _TonalButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool busy;
  final VoidCallback onPressed;

  const _TonalButton({required this.label, required this.icon, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: busy ? null : onPressed,
      style: TextButton.styleFrom(
        backgroundColor: primaryOrange.withValues(alpha: 0.1),
        foregroundColor: primaryOrange,
        disabledForegroundColor: primaryOrange.withValues(alpha: 0.6),
        minimumSize: Size(double.infinity, 44.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
      child: busy
          ? SizedBox.square(dimension: 18.sp, child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17.sp),
                UIHelper.horizontalSpace(6.w),
                Text(label, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800)),
              ],
            ),
    );
  }
}

/// "Activity": the latest status changes as a timeline, newest first.
class WebsiteActivityCard extends StatelessWidget {
  final WebsiteDetail website;

  const WebsiteActivityCard({super.key, required this.website});

  @override
  Widget build(BuildContext context) {
    final items = [...website.history]
      ..sort((a, b) => (b.changedAt ?? DateTime(0)).compareTo(a.changedAt ?? DateTime(0)));
    final shown = items.take(6).toList();
    final muted = AppColorsTheme.textMutedColor(context);

    return PartnerSectionCard(
      accentColor: AccentStripCard.neutralOf(context),
      child: Column(
        children: [
          for (var i = 0; i < shown.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 16.w,
                    child: Column(
                      children: [
                        UIHelper.verticalSpace(3.h),
                        Container(
                          width: 10.w,
                          height: 10.w,
                          decoration: BoxDecoration(
                            color: PartnerUi.tone(shown[i].label),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColorsTheme.cardBg(context), width: 2),
                          ),
                        ),
                        if (i < shown.length - 1)
                          Expanded(child: Container(width: 2, color: AppColorsTheme.borderColor(context))),
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: i < shown.length - 1 ? 14.h : 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  shown[i].label,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColorsTheme.textMainColor(context),
                                  ),
                                ),
                              ),
                              Text(PartnerUi.date(shown[i].changedAt), style: TextStyle(fontSize: 11.sp, color: muted)),
                            ],
                          ),
                          if (shown[i].note != null) ...[
                            UIHelper.verticalSpace(2.h),
                            Text(shown[i].note!, style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: muted)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
