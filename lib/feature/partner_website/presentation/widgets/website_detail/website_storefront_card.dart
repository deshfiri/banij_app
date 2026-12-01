import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../model/partner_website_models.dart';
import '../partner_ui.dart';

/// "Storefront": connection health and last sync with Sync now, then the
/// maintenance switch (both only when `can.manage`).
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

    return PartnerSectionCard(
      title: 'Connection'.tr,
      icon: Icons.sync_alt_rounded,
      trailing: website.healthLabel == null
          ? null
          : PartnerStatusChip(label: website.healthLabel!, icon: Icons.check_circle_outline_rounded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _Fact(icon: Icons.schedule_rounded, label: 'Last synchronised'.tr, value: PartnerUi.dateTime(website.lastSyncedAt))),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: website.apiConnectedAt != null
                    ? _Fact(icon: Icons.link_rounded, label: 'Connected since'.tr, value: PartnerUi.date(website.apiConnectedAt))
                    : _Fact(icon: Icons.language_rounded, label: 'Address'.tr, value: website.host.isEmpty ? '—' : website.host),
              ),
            ],
          ),
          if (onSync != null) ...[
            UIHelper.verticalSpace(14.h),
            PartnerActionButton(label: 'Sync now'.tr, icon: Icons.sync_rounded, filled: true, busy: syncing, onPressed: onSync),
            UIHelper.verticalSpace(6.h),
            Text(
              'Pushes your catalogue and stock to the storefront. Once a minute.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5.sp, color: muted),
            ),
          ],
          if (onMaintenanceChanged != null) ...[
            Divider(height: 28.h, color: AppColorsTheme.borderColor(context)),
            Row(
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
                    ? SizedBox.square(dimension: 22.sp, child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange))
                    : Switch.adaptive(
                        value: website.inMaintenance,
                        activeTrackColor: primaryOrange,
                        onChanged: onMaintenanceChanged,
                      ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Fact({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.sp, color: primaryOrange),
          UIHelper.horizontalSpace(8.w),
          Expanded(child: PartnerLabelValue(label: label, value: value)),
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
      title: 'Status history'.tr,
      icon: Icons.history_rounded,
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
