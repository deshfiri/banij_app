import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/toast.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/partner_website_models.dart';

/// Top of the website detail: address (copyable), live state and three
/// quick figures — what is still to pay, and the domain's and hosting's days
/// left. Counts and dates only; amounts stay as the server formats them.
class WebsiteOverviewCard extends StatelessWidget {
  final WebsiteDetail website;

  const WebsiteOverviewCard({super.key, required this.website});

  void _copyAddress() {
    Clipboard.setData(ClipboardData(text: website.host));
    ToastUtil.showSuccessMessage('Address copied'.tr);
  }

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final liveColor = website.isLive ? successGreen : muted;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: DashboardCardDecoration.of(context, radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(Icons.storefront_rounded, color: Colors.white, size: 22.sp),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      website.host.isEmpty ? website.name : website.host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: main),
                    ),
                    UIHelper.verticalSpace(4.h),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 8.sp, color: liveColor),
                        UIHelper.horizontalSpace(6.w),
                        Flexible(
                          child: Text(
                            (website.isLive ? 'Live — open to customers' : 'Not open to customers yet').tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: liveColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (website.host.isNotEmpty)
                IconButton(
                  tooltip: 'Copy address'.tr,
                  onPressed: _copyAddress,
                  icon: Icon(Icons.copy_rounded, size: 18.sp, color: primaryOrange),
                ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          Row(
            children: [
              Expanded(child: _toPay(context)),
              UIHelper.horizontalSpace(8.w),
              Expanded(child: _daysLeft(context, 'Domain'.tr, website.domains.firstOrNull?.daysRemaining, hasTerm: website.domains.isNotEmpty)),
              UIHelper.horizontalSpace(8.w),
              Expanded(child: _daysLeft(context, 'Hosting'.tr, website.hostings.firstOrNull?.daysRemaining, hasTerm: website.hostings.isNotEmpty)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toPay(BuildContext context) {
    final unpaid = website.outstandingCharges.length;
    return _Stat(
      label: 'To pay'.tr,
      value: unpaid == 0 ? 'All paid'.tr : '$unpaid ${(unpaid == 1 ? 'charge' : 'charges').tr}',
      color: unpaid == 0 ? successGreen : warningYellow,
    );
  }

  Widget _daysLeft(BuildContext context, String label, int? days, {required bool hasTerm}) {
    if (!hasTerm || days == null) {
      return _Stat(label: label, value: hasTerm ? '—' : 'Not started'.tr, color: AppColorsTheme.textMutedColor(context));
    }
    return _Stat(label: label, value: '$days ${'days left'.tr}', color: TermUrgency.color(days));
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMutedColor(context)),
          ),
          UIHelper.verticalSpace(3.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, maxLines: 1, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900, color: color)),
          ),
        ],
      ),
    );
  }
}

/// Suspension or maintenance notice under the overview.
class WebsiteNoticeBanner extends StatelessWidget {
  final WebsiteDetail website;

  const WebsiteNoticeBanner({super.key, required this.website});

  @override
  Widget build(BuildContext context) {
    final (String? title, String? message, Color color, IconData icon) = switch (website) {
      WebsiteDetail(suspensionReason: final reason?) => ('Website suspended'.tr, reason, errorRed, Icons.block_rounded),
      WebsiteDetail(inMaintenance: true) => (
          'In maintenance mode'.tr,
          website.maintenanceMessage ?? 'Visitors see a maintenance page until you turn it off.'.tr,
          infoBlue,
          Icons.construction_rounded,
        ),
      _ => (null, null, infoBlue, Icons.info_outline_rounded),
    };
    if (title == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: color),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context))),
                if (message != null) ...[
                  UIHelper.verticalSpace(2.h),
                  Text(message, style: TextStyle(fontSize: 12.sp, height: 1.35, color: AppColorsTheme.textMutedColor(context))),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Colour for days left on a domain or hosting term: red under 15 days,
/// amber under 45, green otherwise.
abstract final class TermUrgency {
  static Color color(int days) {
    if (days < 15) return errorRed;
    if (days < 45) return warningYellow;
    return successGreen;
  }

  /// Share of the term still to run (0–1), or null without both dates.
  static double? remaining(DateTime? start, DateTime? end, int? daysLeft) {
    if (start == null || end == null || daysLeft == null) return null;
    final total = end.difference(start).inDays;
    if (total <= 0) return null;
    return (daysLeft / total).clamp(0.0, 1.0);
  }
}
