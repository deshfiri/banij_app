import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/partner_website_models.dart';
import '../partner_ui.dart';

/// "Billing": wallet balance with Top up, unpaid charges with Pay (when
/// `can.pay`), and the paid ones folded away. Amounts as the server sends them.
class WebsiteBillingCard extends StatelessWidget {
  final WebsiteDetail website;
  final bool Function(String id) isBusy;
  final ValueChanged<WebsiteCharge> onPay;
  final VoidCallback onTopUp;

  const WebsiteBillingCard({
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
    final divider = Divider(height: 1, color: AppColorsTheme.borderColor(context));

    return PartnerSectionCard(
      accentColor: AccentStripCard.accentAt(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WalletStrip(available: website.walletAvailable?.display, onTopUp: onTopUp),
          UIHelper.verticalSpace(14.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  (outstanding.isEmpty ? 'Charges' : 'Unpaid charges').tr.toUpperCase(),
                  style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: muted),
                ),
              ),
              if (outstanding.isNotEmpty) PartnerStatusChip(label: '${outstanding.length} ${'unpaid'.tr}', status: 'due'),
            ],
          ),
          UIHelper.verticalSpace(4.h),
          if (outstanding.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Row(
                children: [
                  Icon(Icons.verified_rounded, size: 18.sp, color: successGreen),
                  UIHelper.horizontalSpace(8.w),
                  Expanded(child: PartnerEmptyLine('Nothing is owed on this website.'.tr)),
                ],
              ),
            )
          else
            for (var i = 0; i < outstanding.length; i++) ...[
              if (i > 0) divider,
              _ChargeRow(
                charge: outstanding[i],
                busy: isBusy(outstanding[i].id),
                onPay: website.can.pay ? () => onPay(outstanding[i]) : null,
              ),
            ],
          if (paid.isNotEmpty) ...[
            divider,
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                iconColor: muted,
                collapsedIconColor: muted,
                title: Text(
                  '${'Paid charges'.tr} (${paid.length})',
                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: muted),
                ),
                children: [for (final charge in paid) _ChargeRow(charge: charge, busy: false, onPay: null)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Wallet balance (charges are paid from it) and Top up.
class _WalletStrip extends StatelessWidget {
  final String? available;
  final VoidCallback onTopUp;

  const _WalletStrip({required this.available, required this.onTopUp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 6.w, 10.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: primaryOrange.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(Icons.account_balance_wallet_rounded, size: 20.sp, color: primaryOrange),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wallet balance'.tr,
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMutedColor(context)),
                ),
                Text(
                  available ?? '—',
                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onTopUp,
            icon: Icon(Icons.add_rounded, size: 16.sp),
            label: Text('Top up'.tr, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800)),
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
          ),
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
    final main = AppColorsTheme.textMainColor(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(charge.typeLabel, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: main)),
                UIHelper.verticalSpace(4.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 4.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (charge.statusLabel.isNotEmpty) PartnerStatusChip(label: charge.statusLabel, status: charge.status),
                    if (when != null)
                      Text(when, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
                  ],
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(charge.amount?.display ?? '—', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w900, color: main)),
              if (onPay != null) ...[
                UIHelper.verticalSpace(6.h),
                PartnerActionButton(label: 'Pay'.tr, icon: Icons.lock_rounded, filled: true, busy: busy, onPressed: onPay),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
