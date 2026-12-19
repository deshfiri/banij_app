import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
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
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryOrange, secondaryOrange],
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(color: primaryOrange.withValues(alpha: 0.28), blurRadius: 10.r, offset: const Offset(0, 4)),
                  ],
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
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800, color: main),
                    ),
                    UIHelper.verticalSpace(5.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: liveColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 7.sp, color: liveColor),
                          UIHelper.horizontalSpace(5.w),
                          Flexible(
                            child: Text(
                              (website.isLive ? 'Live — open to customers' : 'Not open to customers yet').tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: liveColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (website.host.isNotEmpty) ...[
                UIHelper.horizontalSpace(8.w),
                Material(
                  color: AppColorsTheme.innerCardBg(context),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Copy address'.tr,
                    onPressed: _copyAddress,
                    icon: Icon(Icons.copy_rounded, size: 17.sp, color: primaryOrange),
                  ),
                ),
              ],
            ],
          ),
          UIHelper.verticalSpace(16.h),
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: _toPay(context)),
                  _divider(context),
                  Expanded(
                    child: _daysLeft(context, Icons.language_rounded, 'Domain'.tr, website.domains.firstOrNull?.daysRemaining,
                        hasTerm: website.domains.isNotEmpty),
                  ),
                  _divider(context),
                  Expanded(
                    child: _daysLeft(context, Icons.dns_rounded, 'Hosting'.tr, website.hostings.firstOrNull?.daysRemaining,
                        hasTerm: website.hostings.isNotEmpty),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) =>
      VerticalDivider(width: 1, thickness: 1, color: AppColorsTheme.borderColor(context));

  Widget _toPay(BuildContext context) {
    final unpaid = website.outstandingCharges.length;
    return _Stat(
      icon: Icons.receipt_long_rounded,
      label: 'To pay'.tr,
      value: unpaid == 0 ? 'All paid'.tr : '$unpaid ${(unpaid == 1 ? 'charge' : 'charges').tr}',
      color: unpaid == 0 ? successGreen : warningYellow,
    );
  }

  Widget _daysLeft(BuildContext context, IconData icon, String label, int? days, {required bool hasTerm}) {
    if (!hasTerm || days == null) {
      return _Stat(icon: icon, label: label, value: hasTerm ? '—' : 'Not started'.tr, color: null);
    }
    return _Stat(icon: icon, label: label, value: '$days ${'days left'.tr}', color: TermUrgency.color(days));
  }
}

/// One figure in the overview strip: label with a small icon, value below
/// (coloured when it signals something, plain otherwise).
class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _Stat({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13.sp, color: color ?? muted),
              UIHelper.horizontalSpace(4.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: muted),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(5.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w900, color: color ?? muted),
            ),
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
