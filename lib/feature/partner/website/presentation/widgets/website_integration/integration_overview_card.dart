import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../partner_ui.dart';
import '../website_orders/order_ui.dart';

/// Top of the integration screen: whether the storefront is connected (and
/// since when), the API address it calls (copyable), the last sync, and
/// Sync now (once a minute).
class IntegrationOverviewCard extends StatelessWidget {
  final DateTime? connectedAt;
  final String? healthLabel;
  final DateTime? lastSyncedAt;
  final String? apiBase;
  final bool syncing;
  final DateTime? syncStartedAt;
  final VoidCallback? onSync;
  final void Function(String text, String what) onCopy;

  const IntegrationOverviewCard({
    super.key,
    required this.connectedAt,
    required this.healthLabel,
    required this.lastSyncedAt,
    required this.apiBase,
    required this.syncing,
    required this.syncStartedAt,
    required this.onSync,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final connected = connectedAt != null;
    final color = connected ? successGreen : AppColorsTheme.textMutedColor(context);
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final border = AppColorsTheme.borderColor(context);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: DashboardCardDecoration.of(context, radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(connected ? Icons.link_rounded : Icons.link_off_rounded, size: 22.sp, color: color),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (connected ? 'Storefront connected' : 'Not connected yet').tr,
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w900, color: main),
                    ),
                    UIHelper.verticalSpace(3.h),
                    Text(
                      '${'First connected'.tr}: ${connected ? PartnerUi.dateTime(connectedAt) : 'Never'.tr}',
                      style: TextStyle(fontSize: 11.5.sp, color: muted),
                    ),
                  ],
                ),
              ),
              if (healthLabel != null)
                OrderToneChip(label: healthLabel!, tone: connected ? 'success' : 'neutral', icon: Icons.favorite_border_rounded),
            ],
          ),
          if (apiBase != null) ...[
            UIHelper.verticalSpace(14.h),
            Container(
              padding: EdgeInsets.only(left: 12.w),
              decoration: BoxDecoration(
                color: AppColorsTheme.innerCardBg(context),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Icon(Icons.api_rounded, size: 16.sp, color: muted),
                  UIHelper.horizontalSpace(8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('API address'.tr, style: TextStyle(fontSize: 10.5.sp, color: muted)),
                        Text(
                          apiBase!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: main),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy'.tr,
                    onPressed: () => onCopy(apiBase!, 'API address'.tr),
                    icon: Icon(Icons.copy_rounded, size: 16.sp, color: primaryOrange),
                  ),
                ],
              ),
            ),
          ],
          UIHelper.verticalSpace(12.h),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 15.sp, color: muted),
              UIHelper.horizontalSpace(6.w),
              Expanded(
                child: Text(
                  syncStartedAt != null
                      ? 'Sync started just now.'.tr
                      : '${'Last synchronised'.tr}: ${lastSyncedAt == null ? 'Never'.tr : PartnerUi.dateTime(lastSyncedAt)}',
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: main),
                ),
              ),
            ],
          ),
          if (onSync != null) ...[
            UIHelper.verticalSpace(12.h),
            TextButton(
              onPressed: syncing ? null : onSync,
              style: TextButton.styleFrom(
                backgroundColor: primaryOrange.withValues(alpha: 0.1),
                foregroundColor: primaryOrange,
                minimumSize: Size(double.infinity, 44.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: syncing
                  ? SizedBox.square(dimension: 18.sp, child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sync_rounded, size: 17.sp),
                        UIHelper.horizontalSpace(6.w),
                        Text('Sync now'.tr, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800)),
                      ],
                    ),
            ),
            UIHelper.verticalSpace(6.h),
            Text(
              'Pushes your catalogue and stock to the storefront. Once a minute.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5.sp, color: muted),
            ),
          ],
        ],
      ),
    );
  }
}
