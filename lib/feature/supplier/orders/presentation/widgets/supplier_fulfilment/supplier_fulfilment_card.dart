import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_fulfilment_model.dart';
import '../../../../core/presentation/widgets/supplier_status_pill.dart';

/// Translation for [key], else [fallback], else [raw] made readable.
String _labelFor(String key, String fallback, String raw) {
  final translated = key.tr;
  if (translated != key) return translated;
  if (fallback.isNotEmpty) return fallback;
  if (raw.isEmpty) return '';
  final words = raw.replaceAll('_', ' ');
  return words[0].toUpperCase() + words.substring(1);
}

/// "Mark ready", "Decline"… for an advance action.
String supplierFulfilmentActionLabel(String action) => _labelFor('supplier_fulfilment_action_$action', '', action);

/// The commitment's status in the app's language (API label as fallback).
String supplierFulfilmentStatusLabel(SupplierFulfilmentModel commitment) =>
    _labelFor('supplier_fulfilment_status_${commitment.status}', commitment.statusLabel, commitment.status);

/// "Ready stock", "On demand", "Pre-order".
String supplierSupplyModeLabel(SupplierFulfilmentModel commitment) =>
    _labelFor('supplier_supply_mode_${commitment.supplyMode}', commitment.supplyModeLabel, commitment.supplyMode);

IconData _statusIcon(String status) => switch (status) {
  'awaiting_confirmation' => Icons.hourglass_top_rounded,
  'confirmed' => Icons.thumb_up_alt_outlined,
  'preparing' => Icons.inventory_outlined,
  'ready' => Icons.check_circle_outline_rounded,
  'failed' => Icons.error_outline_rounded,
  'cancelled' => Icons.cancel_outlined,
  _ => Icons.assignment_outlined,
};

IconData _supplyModeIcon(String mode) => switch (mode) {
  'on_demand' => Icons.precision_manufacturing_outlined,
  'pre_order' => Icons.event_outlined,
  _ => Icons.inventory_2_outlined,
};

IconData _actionIcon(String action) => switch (action) {
  SupplierFulfilmentAction.confirm => Icons.check_rounded,
  SupplierFulfilmentAction.startPreparing => Icons.play_arrow_rounded,
  SupplierFulfilmentAction.markReady => Icons.task_alt_rounded,
  _ => Icons.arrow_forward_rounded,
};

String _dateTime(DateTime value) => DateFormat('d MMM yyyy, h:mm a').format(value.toLocal());

/// One fulfilment commitment: product, reference and SKU with its status
/// and supply mode; quantity, lead time and due date; the confirmation
/// deadline, expected-ready time or failure / cancellation reason; and a
/// button for each move the supplier may make now ([onAction]).
class SupplierFulfilmentCard extends StatelessWidget {
  final SupplierFulfilmentModel commitment;

  /// A move for this commitment is being sent.
  final bool busy;
  final ValueChanged<String> onAction;

  /// Opens the commitment's detail.
  final VoidCallback? onTap;

  /// Now, for deadlines (tests pass a fixed time).
  final DateTime? now;

  const SupplierFulfilmentCard({
    super.key,
    required this.commitment,
    required this.onAction,
    this.busy = false,
    this.now,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColorsTheme.textMutedColor(context);
    final border = AppColorsTheme.borderColor(context);
    final (toneColor, _) = ToneBadge.styleFor(commitment.statusTone);
    final radius = BorderRadius.circular(18.r);
    final subtitle = [
      commitment.reference,
      if (commitment.sku.isNotEmpty) 'supplier_fulfilment_sku'.trParams({'sku': commitment.sku}),
    ].where((part) => part.isNotEmpty).join(' · ');
    final statusLabel = supplierFulfilmentStatusLabel(commitment);
    final supplyMode = supplierSupplyModeLabel(commitment);
    final due = commitment.due;
    final lead = commitment.leadTimeDays;
    final actions = commitment.isTerminal
        ? const <String>[]
        : [
            // Decline on the left, the forward moves on the right.
            ...commitment.availableActions.where((a) => a == SupplierFulfilmentAction.decline),
            ...commitment.availableActions.where((a) => a != SupplierFulfilmentAction.decline),
          ];

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.16), width: 1.w),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status icon, product, reference · SKU, status and supply mode.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: toneColor.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(_statusIcon(commitment.status), color: toneColor, size: 20.sp),
                  ),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          commitment.productName.isEmpty ? commitment.reference : commitment.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            height: 1.25,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.sp, color: muted),
                          ),
                        ],
                        UIHelper.verticalSpace(7.h),
                        Wrap(
                          spacing: 6.w,
                          runSpacing: 6.h,
                          children: [
                            if (statusLabel.isNotEmpty)
                              SupplierStatusPill(label: statusLabel, tone: commitment.statusTone),
                            if (supplyMode.isNotEmpty)
                              SupplierStatusPill(
                                label: supplyMode,
                                tone: 'neutral',
                                icon: _supplyModeIcon(commitment.supplyMode),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              UIHelper.verticalSpace(12.h),
              // Quantity · lead time · due.
              Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: AppColorsTheme.innerCardBg(context),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _Figure(
                          label: 'supplier_payable_quantity'.tr,
                          value: commitment.quantity?.toString() ?? '—',
                        ),
                      ),
                      VerticalDivider(width: 1, thickness: 1, color: border),
                      Expanded(
                        child: _Figure(
                          label: 'supplier_fulfilment_lead_time'.tr,
                          value: lead == null ? '—' : 'supplier_fulfilment_lead_days'.trParams({'count': '$lead'}),
                        ),
                      ),
                      VerticalDivider(width: 1, thickness: 1, color: border),
                      Expanded(
                        child: _Figure(
                          label: 'supplier_fulfilment_due'.tr,
                          value: due == null ? '—' : DateFormat('d MMM yyyy').format(due.toLocal()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ..._notes(context),
              if (actions.isNotEmpty) ...[
                UIHelper.verticalSpace(14.h),
                Row(
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) UIHelper.horizontalSpace(10.w),
                      Expanded(child: _actionButton(context, actions[i])),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Deadline, expected-ready time and why it failed or was cancelled.
  List<Widget> _notes(BuildContext context) {
    final notes = <Widget>[];
    final confirmationDue = commitment.confirmationDue;
    if (commitment.isAwaitingConfirmation && confirmationDue != null) {
      final overdue = confirmationDue.isBefore(now ?? DateTime.now());
      notes.add(
        _Note(
          icon: overdue ? Icons.warning_amber_rounded : Icons.timer_outlined,
          color: overdue ? errorRed : warningYellow,
          text: (overdue ? 'supplier_fulfilment_confirm_overdue' : 'supplier_fulfilment_confirm_by').trParams({
            'date': _dateTime(confirmationDue),
          }),
        ),
      );
    }
    final expectedReady = commitment.expectedReady;
    if (expectedReady != null && !commitment.isTerminal) {
      notes.add(
        _Note(
          icon: Icons.event_available_outlined,
          color: infoBlue,
          text: 'supplier_fulfilment_expected_ready'.trParams({'date': _dateTime(expectedReady)}),
        ),
      );
    }
    if (commitment.failedReason.isNotEmpty) {
      notes.add(
        _Note(
          icon: Icons.error_outline_rounded,
          color: errorRed,
          text: 'supplier_fulfilment_failed_reason'.trParams({'reason': commitment.failedReason}),
        ),
      );
    }
    if (commitment.cancelledReason.isNotEmpty) {
      notes.add(
        _Note(
          icon: Icons.block_rounded,
          color: AppColorsTheme.textMutedColor(context),
          text: 'supplier_fulfilment_cancelled_reason'.trParams({'reason': commitment.cancelledReason}),
        ),
      );
    }
    return [
      for (final note in notes) ...[UIHelper.verticalSpace(10.h), note],
    ];
  }

  Widget _actionButton(BuildContext context, String action) {
    final label = supplierFulfilmentActionLabel(action);
    if (action == SupplierFulfilmentAction.decline) {
      return SizedBox(
        height: 42.h,
        child: OutlinedButton.icon(
          onPressed: busy ? null : () => onAction(action),
          icon: Icon(Icons.close_rounded, size: 16.sp),
          label: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: errorRed,
            side: BorderSide(color: errorRed.withValues(alpha: busy ? 0.3 : 0.6)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
          ),
        ),
      );
    }
    return GradientButton(
      label: label,
      trailingIcon: _actionIcon(action),
      height: 42.h,
      fontSize: 13.sp,
      isLoading: busy,
      onPressed: () => onAction(action),
    );
  }
}

/// Small label over a bold value, centred.
class _Figure extends StatelessWidget {
  final String label;
  final String value;

  const _Figure({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
          UIHelper.verticalSpace(3.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tinted line with an icon: a deadline, a date or a reason.
class _Note extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Note({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15.sp, color: color),
          UIHelper.horizontalSpace(8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 11.5.sp, height: 1.35, fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
