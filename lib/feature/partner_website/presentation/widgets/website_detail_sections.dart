import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../model/partner_website_models.dart';
import 'partner_ui.dart';

/// Maintenance or suspension notice at the top of the detail screen.
class WebsiteNoticeBanner extends StatelessWidget {
  final WebsiteDetail website;

  const WebsiteNoticeBanner({super.key, required this.website});

  @override
  Widget build(BuildContext context) {
    final (String? title, String? message, Color color) = switch (website) {
      WebsiteDetail(suspensionReason: final reason?) => ('Website suspended'.tr, reason, errorRed),
      WebsiteDetail(inMaintenance: true) => (
          'In maintenance mode'.tr,
          website.maintenanceMessage ?? 'Visitors see a maintenance page until you turn it off.'.tr,
          infoBlue,
        ),
      _ => (null, null, infoBlue),
    };
    if (title == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18.sp, color: color),
          UIHelper.horizontalSpace(8.w),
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

/// Manage tiles (shown when `can.manage`).
class WebsiteManageGrid extends StatelessWidget {
  final VoidCallback onProducts;
  final VoidCallback onCategories;

  const WebsiteManageGrid({super.key, required this.onProducts, required this.onCategories});

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, String subtitle, VoidCallback onTap) => Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18.r),
              child: Ink(
                padding: EdgeInsets.all(14.w),
                decoration: DashboardCardDecoration.of(context, radius: 18),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: primaryOrange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(icon, color: primaryOrange, size: 20.sp),
                    ),
                    UIHelper.horizontalSpace(10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context))),
                          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColorsTheme.textMutedColor(context), size: 20.sp),
                  ],
                ),
              ),
            ),
          ),
        );

    return Row(
      children: [
        tile(Icons.inventory_2_outlined, 'Products'.tr, 'Add, price & publish'.tr, onProducts),
        UIHelper.horizontalSpace(10.w),
        tile(Icons.category_outlined, 'Categories'.tr, 'Organise your store'.tr, onCategories),
      ],
    );
  }
}

/// Wallet balance and the website's charges, with Pay on unpaid ones.
class WebsiteChargesCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool Function(String id) isBusy;
  final ValueChanged<WebsiteCharge> onPay;
  final VoidCallback onTopUp;

  const WebsiteChargesCard({
    super.key,
    required this.website,
    required this.isBusy,
    required this.onPay,
    required this.onTopUp,
  });

  @override
  Widget build(BuildContext context) {
    final outstanding = website.outstandingCharges;
    final paid = website.charges.where((c) => !c.isOutstanding).toList();
    final muted = AppColorsTheme.textMutedColor(context);

    return PartnerSectionCard(
      title: 'Charges'.tr,
      icon: Icons.receipt_long_outlined,
      trailing: outstanding.isEmpty ? null : TextButton(onPressed: onTopUp, child: Text('Top up wallet'.tr)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${'Wallet available'.tr}: ${website.walletAvailable?.display ?? '—'}',
            style: TextStyle(fontSize: 12.5.sp, color: muted, fontWeight: FontWeight.w600),
          ),
          UIHelper.verticalSpace(10.h),
          if (outstanding.isEmpty)
            PartnerEmptyLine('Nothing is owed on this website.'.tr)
          else
            for (final charge in outstanding) _ChargeRow(charge: charge, busy: isBusy(charge.id), onPay: website.can.pay ? () => onPay(charge) : null),
          if (paid.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text('${'Paid'.tr} (${paid.length})', style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: muted)),
                children: [for (final charge in paid) _ChargeRow(charge: charge, busy: false, onPay: null)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChargeRow extends StatelessWidget {
  final WebsiteCharge charge;
  final bool busy;
  final VoidCallback? onPay;

  const _ChargeRow({required this.charge, required this.busy, required this.onPay});

  @override
  Widget build(BuildContext context) {
    final when = charge.paidAt != null
        ? '${'Paid'.tr} ${PartnerUi.date(charge.paidAt)}'
        : (charge.dueAt != null ? '${'Due'.tr} ${PartnerUi.date(charge.dueAt)}' : null);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(charge.typeLabel, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context))),
                UIHelper.verticalSpace(3.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 4.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (charge.statusLabel.isNotEmpty) PartnerStatusChip(label: charge.statusLabel, status: charge.status),
                    if (when != null) Text(when, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
                  ],
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(charge.amount?.display ?? '—', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context))),
              if (onPay != null) ...[
                UIHelper.verticalSpace(6.h),
                PartnerActionButton(label: 'Pay'.tr, filled: true, busy: busy, onPressed: onPay),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Domain terms with Renew (when `can.pay`).
class WebsiteDomainsCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool Function(String id) isBusy;
  final ValueChanged<WebsiteDomain> onRenew;

  const WebsiteDomainsCard({super.key, required this.website, required this.isBusy, required this.onRenew});

  @override
  Widget build(BuildContext context) {
    return PartnerSectionCard(
      title: 'Domain'.tr,
      icon: Icons.language_rounded,
      child: website.domains.isEmpty
          ? PartnerEmptyLine('No domain term yet.'.tr)
          : Column(
              children: [
                for (final domain in website.domains)
                  _TermRow(
                    title: domain.domain,
                    mono: true,
                    statusLabel: domain.statusLabel,
                    status: domain.status,
                    lines: [
                      if (domain.registeredAt != null) '${'Registered'.tr} ${PartnerUi.date(domain.registeredAt)}',
                      if (domain.expiresAt != null) '${'Expires'.tr} ${PartnerUi.date(domain.expiresAt)}',
                      if (domain.daysRemaining != null) '${domain.daysRemaining} ${'day(s) left'.tr}',
                      if (domain.fee != null) '${'Renewal fee'.tr} ${domain.fee!.display}',
                    ],
                    busy: isBusy(domain.id),
                    onRenew: website.can.pay && domain.id.isNotEmpty ? () => onRenew(domain) : null,
                  ),
              ],
            ),
    );
  }
}

/// Hosting terms with Renew (when `can.pay`).
class WebsiteHostingsCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool Function(String id) isBusy;
  final ValueChanged<WebsiteHosting> onRenew;

  const WebsiteHostingsCard({super.key, required this.website, required this.isBusy, required this.onRenew});

  @override
  Widget build(BuildContext context) {
    return PartnerSectionCard(
      title: 'Hosting'.tr,
      icon: Icons.dns_outlined,
      child: website.hostings.isEmpty
          ? PartnerEmptyLine('No hosting term has started yet.'.tr)
          : Column(
              children: [
                for (final hosting in website.hostings)
                  _TermRow(
                    title: hosting.plan,
                    statusLabel: hosting.statusLabel,
                    status: hosting.status,
                    lines: [
                      if (hosting.startedAt != null) '${'Started'.tr} ${PartnerUi.date(hosting.startedAt)}',
                      if (hosting.expiresAt != null) '${'Expires'.tr} ${PartnerUi.date(hosting.expiresAt)}',
                      if (hosting.daysRemaining != null) '${hosting.daysRemaining} ${'day(s) left'.tr}',
                      if (hosting.fee != null) '${'Renewal fee'.tr} ${hosting.fee!.display}',
                    ],
                    busy: isBusy(hosting.id),
                    onRenew: website.can.pay && hosting.id.isNotEmpty ? () => onRenew(hosting) : null,
                  ),
              ],
            ),
    );
  }
}

class _TermRow extends StatelessWidget {
  final String title;
  final bool mono;
  final String statusLabel;
  final String status;
  final List<String> lines;
  final bool busy;
  final VoidCallback? onRenew;

  const _TermRow({
    required this.title,
    this.mono = false,
    required this.statusLabel,
    required this.status,
    required this.lines,
    required this.busy,
    required this.onRenew,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: mono ? 'monospace' : null,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (statusLabel.isNotEmpty) ...[
                  UIHelper.verticalSpace(4.h),
                  PartnerStatusChip(label: statusLabel, status: status, icon: Icons.check_circle_outline_rounded),
                ],
                for (final line in lines)
                  Padding(
                    padding: EdgeInsets.only(top: 3.h),
                    child: Text(line, style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context))),
                  ),
              ],
            ),
          ),
          if (onRenew != null) ...[
            UIHelper.horizontalSpace(8.w),
            PartnerActionButton(label: 'Renew'.tr, icon: Icons.autorenew_rounded, busy: busy, onPressed: onRenew),
          ],
        ],
      ),
    );
  }
}

/// Connection health, last sync and address, with Sync now.
class WebsiteConnectionCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool syncing;
  final VoidCallback? onSync;

  const WebsiteConnectionCard({super.key, required this.website, required this.syncing, required this.onSync});

  @override
  Widget build(BuildContext context) {
    return PartnerSectionCard(
      title: 'Connection'.tr,
      icon: Icons.sync_alt_rounded,
      trailing: website.healthLabel == null ? null : PartnerStatusChip(label: website.healthLabel!, icon: Icons.check_circle_outline_rounded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: PartnerLabelValue(label: 'Last synchronised'.tr, value: PartnerUi.dateTime(website.lastSyncedAt))),
              UIHelper.horizontalSpace(10.w),
              Expanded(child: PartnerLabelValue(label: 'Address'.tr, value: website.host.isEmpty ? '—' : website.host, mono: true)),
            ],
          ),
          if (onSync != null) ...[
            UIHelper.verticalSpace(12.h),
            SizedBox(
              width: double.infinity,
              child: PartnerActionButton(label: 'Sync now'.tr, icon: Icons.sync_rounded, busy: syncing, onPressed: onSync),
            ),
            UIHelper.verticalSpace(4.h),
            Text(
              'Pushes your catalogue and stock to the storefront. Once a minute.'.tr,
              style: TextStyle(fontSize: 10.5.sp, color: AppColorsTheme.textMutedColor(context)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Maintenance mode switch (when `can.manage`).
class WebsiteMaintenanceCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool busy;
  final ValueChanged<bool> onChanged;

  const WebsiteMaintenanceCard({super.key, required this.website, required this.busy, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PartnerSectionCard(
      title: 'Maintenance mode'.tr,
      icon: Icons.construction_rounded,
      trailing: busy
          ? SizedBox.square(dimension: 20.sp, child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange))
          : Switch.adaptive(value: website.inMaintenance, activeTrackColor: primaryOrange, onChanged: onChanged),
      child: PartnerEmptyLine(
        website.inMaintenance
            ? (website.maintenanceMessage ?? 'Your storefront shows a maintenance page.'.tr)
            : 'While on, visitors see a maintenance page instead of your storefront.'.tr,
      ),
    );
  }
}

/// The latest status changes.
class WebsiteHistoryCard extends StatelessWidget {
  final WebsiteDetail website;

  const WebsiteHistoryCard({super.key, required this.website});

  @override
  Widget build(BuildContext context) {
    final items = [...website.history]..sort((a, b) => (b.changedAt ?? DateTime(0)).compareTo(a.changedAt ?? DateTime(0)));
    return PartnerSectionCard(
      title: 'Status history'.tr,
      icon: Icons.history_rounded,
      child: Column(
        children: [
          for (final item in items.take(6))
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Icon(Icons.circle, size: 8.sp, color: PartnerUi.tone(item.label)),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.label, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context))),
                        if (item.note != null)
                          Text(item.note!, style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context))),
                      ],
                    ),
                  ),
                  Text(PartnerUi.date(item.changedAt), style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
