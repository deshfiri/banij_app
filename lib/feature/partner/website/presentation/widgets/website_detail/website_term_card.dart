import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/partner_website_models.dart';
import '../partner_ui.dart';
import 'website_overview_card.dart';

/// One domain or hosting term, as the term card shows it.
class WebsiteTerm {
  final String id;
  final String title;
  final String statusLabel;
  final String status;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final int? daysRemaining;
  final String? fee;
  final bool autoRenew;

  const WebsiteTerm({
    required this.id,
    required this.title,
    required this.statusLabel,
    required this.status,
    this.startedAt,
    this.expiresAt,
    this.daysRemaining,
    this.fee,
    this.autoRenew = false,
  });

  factory WebsiteTerm.domain(WebsiteDomain d) => WebsiteTerm(
        id: d.id,
        title: d.domain,
        statusLabel: d.statusLabel,
        status: d.status,
        startedAt: d.registeredAt,
        expiresAt: d.expiresAt,
        daysRemaining: d.daysRemaining,
        fee: d.fee?.display,
        autoRenew: d.autoRenew,
      );

  factory WebsiteTerm.hosting(WebsiteHosting h) => WebsiteTerm(
        id: h.id,
        title: h.plan,
        statusLabel: h.statusLabel,
        status: h.status,
        startedAt: h.startedAt,
        expiresAt: h.expiresAt,
        daysRemaining: h.daysRemaining,
        fee: h.fee?.display,
        autoRenew: h.autoRenew,
      );
}

/// Domain or hosting: each term with how long it still runs (bar coloured by
/// urgency), the renewal fee and Renew (when allowed).
class WebsiteTermCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<WebsiteTerm> terms;
  final String emptyText;
  final bool canRenew;
  final bool Function(String id) isBusy;
  final ValueChanged<WebsiteTerm> onRenew;

  const WebsiteTermCard({
    super.key,
    required this.title,
    required this.icon,
    required this.terms,
    required this.emptyText,
    required this.canRenew,
    required this.isBusy,
    required this.onRenew,
  });

  @override
  Widget build(BuildContext context) {
    return PartnerSectionCard(
      title: title,
      icon: icon,
      accentColor: AccentStripCard.accentAt(1),
      child: terms.isEmpty
          ? PartnerEmptyLine(emptyText)
          : Column(
              children: [
                for (var i = 0; i < terms.length; i++) ...[
                  if (i > 0) Divider(height: 24.h, color: AppColorsTheme.borderColor(context)),
                  _TermBlock(
                    term: terms[i],
                    busy: isBusy(terms[i].id),
                    onRenew: canRenew && terms[i].id.isNotEmpty ? () => onRenew(terms[i]) : null,
                  ),
                ],
              ],
            ),
    );
  }
}

class _TermBlock extends StatelessWidget {
  final WebsiteTerm term;
  final bool busy;
  final VoidCallback? onRenew;

  const _TermBlock({required this.term, required this.busy, required this.onRenew});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final days = term.daysRemaining;
    final color = days == null ? muted : TermUrgency.color(days);
    final share = TermUrgency.remaining(term.startedAt, term.expiresAt, days);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                term.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: main),
              ),
            ),
            if (term.statusLabel.isNotEmpty) ...[
              UIHelper.horizontalSpace(8.w),
              PartnerStatusChip(label: term.statusLabel, status: term.status),
            ],
          ],
        ),
        if (days != null) ...[
          UIHelper.verticalSpace(10.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$days ${'days left'.tr}',
                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800, color: color),
                ),
              ),
              if (term.expiresAt != null)
                Text('${'Expires'.tr} ${PartnerUi.date(term.expiresAt)}', style: TextStyle(fontSize: 11.5.sp, color: muted)),
            ],
          ),
          if (share != null) ...[
            UIHelper.verticalSpace(6.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 6.h,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ],
        ] else if (term.expiresAt != null) ...[
          UIHelper.verticalSpace(6.h),
          Text('${'Expires'.tr} ${PartnerUi.date(term.expiresAt)}', style: TextStyle(fontSize: 11.5.sp, color: muted)),
        ],
        UIHelper.verticalSpace(10.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (term.fee != null)
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${'Renewal fee'.tr}  ', style: TextStyle(color: muted)),
                        TextSpan(text: term.fee, style: TextStyle(fontWeight: FontWeight.w800, color: main)),
                      ]),
                      style: TextStyle(fontSize: 12.sp),
                    ),
                  if (term.startedAt != null)
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Text('${'Since'.tr} ${PartnerUi.date(term.startedAt)}', style: TextStyle(fontSize: 11.sp, color: muted)),
                    ),
                  if (term.autoRenew)
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Text('Renews automatically'.tr, style: TextStyle(fontSize: 11.sp, color: successGreen)),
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
      ],
    );
  }
}
