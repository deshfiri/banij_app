import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_integration_models.dart';
import '../partner_ui.dart';
import '../website_orders/order_ui.dart';
import 'integration_copy_row.dart';
import 'integration_empty.dart';
import 'integration_note.dart';
import 'integration_show_more.dart';

export 'integration_copy_row.dart';
export 'integration_empty.dart';
export 'integration_note.dart';

typedef CopyText = void Function(String text, String what);

/// Credentials: each key with its id (copyable), the secret's hint, state
/// and when it was last used. Staff issue, rotate and revoke them.
class IntegrationCredentialsView extends StatelessWidget {
  final List<IntegrationCredential> credentials;
  final CopyText onCopy;

  const IntegrationCredentialsView({super.key, required this.credentials, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    if (credentials.isEmpty) {
      return IntegrationEmpty(
        icon: Icons.key_rounded,
        title: 'No credentials yet'.tr,
        text: 'Banij administration has not issued one for this storefront yet.'.tr,
      );
    }
    final border = AppColorsTheme.borderColor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < credentials.length; i++) ...[
          if (i > 0) Divider(height: 24.h, color: border),
          _CredentialRow(credential: credentials[i], onCopy: onCopy),
        ],
      ],
    );
  }
}

class _CredentialRow extends StatelessWidget {
  final IntegrationCredential credential;
  final CopyText onCopy;

  const _CredentialRow({required this.credential, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final c = credential;
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final tone = c.isActive ? 'success' : (c.status == 'revoked' || c.status == 'expired' ? 'danger' : 'neutral');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _IconBox(icon: Icons.vpn_key_outlined, color: primaryOrange),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: Text(
                c.name ?? 'API key'.tr,
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: main),
              ),
            ),
            OrderToneChip(label: c.statusLabel ?? (c.isActive ? 'Active'.tr : _humanise(c.status)), tone: tone),
          ],
        ),
        if (c.keyId != null) ...[
          UIHelper.verticalSpace(10.h),
          IntegrationCopyRow(
            label: 'Key ID'.tr,
            value: c.keyId!,
            mono: true,
            onCopy: () => onCopy(c.keyId!, 'Key ID'.tr),
          ),
        ],
        UIHelper.verticalSpace(8.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 4.h,
          children: [
            if (c.hint != null) OrderFact(icon: Icons.password_rounded, text: '${'Secret'.tr} ••••${c.hint}'),
            OrderFact(
              icon: Icons.history_rounded,
              text: '${'Last used'.tr}: ${c.lastUsedAt == null ? 'Never'.tr : PartnerUi.dateTime(c.lastUsedAt)}',
            ),
            if (c.expiresAt != null)
              OrderFact(icon: Icons.event_busy_rounded, text: '${'Expires'.tr} ${PartnerUi.date(c.expiresAt)}'),
          ],
        ),
        if (c.hint == null && c.keyId == null) ...[
          UIHelper.verticalSpace(4.h),
          Text(
            'The secret is never shown in the app.'.tr,
            style: TextStyle(fontSize: 11.sp, color: muted),
          ),
        ],
      ],
    );
  }
}

/// Webhook: the HTTPS address the ERP notifies, the secret's hint, whether
/// it is on, and the last rotation.
class IntegrationWebhookView extends StatelessWidget {
  final IntegrationWebhook? webhook;
  final CopyText onCopy;

  const IntegrationWebhookView({super.key, required this.webhook, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final w = webhook;
    if (w == null) {
      return IntegrationEmpty(
        icon: Icons.webhook_rounded,
        title: 'No webhook yet'.tr,
        text: 'No webhook address has been set for this storefront yet.'.tr,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const _IconBox(icon: Icons.webhook_rounded, color: infoBlue),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: Text(
                'Delivery address'.tr,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ),
            OrderToneChip(label: (w.isActive ? 'Active' : 'Paused').tr, tone: w.isActive ? 'success' : 'warning'),
          ],
        ),
        UIHelper.verticalSpace(10.h),
        IntegrationCopyRow(label: 'URL'.tr, value: w.url, onCopy: () => onCopy(w.url, 'Webhook address'.tr)),
        UIHelper.verticalSpace(8.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 4.h,
          children: [
            if (w.secretHint != null)
              OrderFact(icon: Icons.password_rounded, text: '${'Signing secret'.tr} ••••${w.secretHint}'),
            if (w.rotatedAt != null)
              OrderFact(icon: Icons.autorenew_rounded, text: '${'Rotated'.tr} ${PartnerUi.date(w.rotatedAt)}'),
          ],
        ),
        if (w.previousSecretExpiresAt != null) ...[
          UIHelper.verticalSpace(8.h),
          IntegrationNote(
            icon: Icons.info_outline_rounded,
            color: warningYellow,
            text: '${'The previous secret still works until'.tr} ${PartnerUi.dateTime(w.previousSecretExpiresAt)}.',
          ),
        ],
      ],
    );
  }
}

/// Failed synchronisation: deliveries that ran out of automatic retries,
/// each with Retry (same event, same identifier).
class IntegrationFailuresView extends StatelessWidget {
  final List<IntegrationDelivery> failures;
  final bool Function(String id) isBusy;
  final ValueChanged<IntegrationDelivery> onRetry;

  const IntegrationFailuresView({super.key, required this.failures, required this.isBusy, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (failures.isEmpty) {
      return IntegrationEmpty(
        icon: Icons.task_alt_rounded,
        iconColor: successGreen,
        title: 'All caught up'.tr,
        text: 'Nothing is waiting to be retried.'.tr,
      );
    }
    return IntegrationShowMore(
      count: failures.length,
      builder: (i) => _DeliveryRow(
        delivery: failures[i],
        failed: true,
        trailing: PartnerActionButton(
          label: 'Retry'.tr,
          icon: Icons.replay_rounded,
          busy: isBusy(failures[i].eventId),
          onPressed: () => onRetry(failures[i]),
        ),
      ),
    );
  }
}

/// Recent deliveries, newest first.
class IntegrationDeliveriesView extends StatelessWidget {
  final List<IntegrationDelivery> deliveries;

  const IntegrationDeliveriesView({super.key, required this.deliveries});

  @override
  Widget build(BuildContext context) {
    if (deliveries.isEmpty) {
      return IntegrationEmpty(
        icon: Icons.outbox_rounded,
        title: 'No deliveries yet'.tr,
        text: 'Nothing has been sent to this storefront yet.'.tr,
      );
    }
    return IntegrationShowMore(
      count: deliveries.length,
      builder: (i) => _DeliveryRow(delivery: deliveries[i]),
    );
  }
}

class _DeliveryRow extends StatelessWidget {
  final IntegrationDelivery delivery;
  final bool failed;
  final Widget? trailing;

  const _DeliveryRow({required this.delivery, this.failed = false, this.trailing});

  static String toneFor(String status, {bool failed = false}) {
    if (failed || RegExp('fail|gave|dead|error|exhaust').hasMatch(status)) return 'danger';
    if (RegExp('deliver|success|sent|ok').hasMatch(status)) return 'success';
    if (RegExp('pend|retry|queue|wait').hasMatch(status)) return 'warning';
    return 'neutral';
  }

  @override
  Widget build(BuildContext context) {
    final d = delivery;
    final muted = AppColorsTheme.textMutedColor(context);
    final tone = toneFor(d.status, failed: failed);
    final label = d.statusLabel ?? (d.status.isEmpty ? (failed ? 'Failed'.tr : '') : _humanise(d.status));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Icon(Icons.circle, size: 8.sp, color: OrderUi.toneColor(tone)),
        ),
        UIHelper.horizontalSpace(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                d.eventLabel,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(3.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (label.isNotEmpty) OrderToneChip(label: label, tone: tone, dense: true),
                  if (d.responseCode != null)
                    Text(
                      'HTTP ${d.responseCode}',
                      style: TextStyle(fontSize: 11.sp, color: muted),
                    ),
                  if (d.attempts != null)
                    Text(
                      '${d.attempts} ${(d.attempts == 1 ? 'attempt' : 'attempts').tr}',
                      style: TextStyle(fontSize: 11.sp, color: muted),
                    ),
                  Text(
                    PartnerUi.dateTime(d.at),
                    style: TextStyle(fontSize: 11.sp, color: muted),
                  ),
                ],
              ),
              if (d.error != null) ...[
                UIHelper.verticalSpace(4.h),
                Text(
                  d.error!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: errorRed),
                ),
              ],
              if (d.eventId.isNotEmpty) ...[
                UIHelper.verticalSpace(2.h),
                Text(
                  d.eventId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.sp, fontFamily: 'monospace', color: muted),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[UIHelper.horizontalSpace(8.w), trailing!],
      ],
    );
  }
}

/// Recent calls the storefront made, as they were answered. The request id
/// is what support asks for, so tapping a call copies it.
class IntegrationCallsView extends StatelessWidget {
  final List<IntegrationCall> calls;
  final CopyText onCopy;

  const IntegrationCallsView({super.key, required this.calls, required this.onCopy});

  static String toneFor(int? code) {
    if (code == null) return 'neutral';
    if (code >= 500) return 'danger';
    if (code >= 400) return 'warning';
    if (code >= 300) return 'info';
    return 'success';
  }

  @override
  Widget build(BuildContext context) {
    if (calls.isEmpty) {
      return IntegrationEmpty(
        icon: Icons.swap_vert_rounded,
        title: 'No calls yet'.tr,
        text: 'Your storefront has not called yet.'.tr,
      );
    }
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    return IntegrationShowMore(
      count: calls.length,
      builder: (i) {
        final call = calls[i];
        final color = OrderUi.toneColor(toneFor(call.statusCode));
        return InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: call.requestId == null ? null : () => onCopy(call.requestId!, 'Request ID'.tr),
          child: Row(
            children: [
              Container(
                width: 44.w,
                padding: EdgeInsets.symmetric(vertical: 4.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  call.statusCode?.toString() ?? '—',
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w900, color: color),
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          if (call.method.isNotEmpty)
                            TextSpan(
                              text: '${call.method} ',
                              style: const TextStyle(fontWeight: FontWeight.w900, color: infoBlue),
                            ),
                          TextSpan(text: call.path),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                        color: main,
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      [
                        PartnerUi.dateTime(call.at),
                        if (call.durationMs != null) '${call.durationMs} ms',
                        if (call.requestId != null) call.requestId!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5.sp, color: muted),
                    ),
                  ],
                ),
              ),
              if (call.requestId != null) Icon(Icons.copy_rounded, size: 14.sp, color: muted),
            ],
          ),
        );
      },
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBox({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(7.w),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10.r)),
    child: Icon(icon, size: 16.sp, color: color),
  );
}

String _humanise(String value) {
  final words = value.replaceAll(RegExp(r'[_\-.]+'), ' ').trim();
  if (words.isEmpty) return '';
  return words[0].toUpperCase() + words.substring(1);
}
