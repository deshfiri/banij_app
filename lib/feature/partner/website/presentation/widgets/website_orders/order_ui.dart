import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_order_models.dart';

/// Labels and colours for website orders.
abstract final class OrderUi {
  static const _neutral = Color(0xFF64748B);

  /// The API's tone (`success`, `warning`, `danger`, `info`, `neutral`).
  static Color toneColor(String? tone) => switch ((tone ?? '').toLowerCase()) {
        'success' => successGreen,
        'warning' => warningYellow,
        'danger' => errorRed,
        'info' => infoBlue,
        _ => _neutral,
      };

  /// The header pill reads tone words; neutral shows as info there.
  static String heroTone(String tone) => tone == 'neutral' ? 'info' : tone;

  static String paymentMethod(String method) =>
      (method == OrderPaymentMethod.online ? 'Online payment' : 'Cash on delivery').tr;

  static IconData paymentIcon(String method) =>
      method == OrderPaymentMethod.online ? Icons.credit_card_rounded : Icons.payments_outlined;

  static String? paymentState(String? state) => switch (state) {
        'awaiting' => 'Awaiting payment'.tr,
        'confirming' => 'Confirming payment'.tr,
        'paid' => 'Paid'.tr,
        'failed' => 'Payment failed'.tr,
        'cancelled' => 'Payment cancelled'.tr,
        'reconciliation' => 'Payment under review'.tr,
        'refunded' => 'Refunded'.tr,
        _ => null,
      };

  static String paymentTone(String? state) => switch (state) {
        'paid' => 'success',
        'failed' || 'cancelled' => 'danger',
        'refunded' || 'reconciliation' || 'confirming' => 'info',
        'awaiting' => 'warning',
        _ => 'neutral',
      };

  static String reason(String value) => switch (value) {
        'damaged' => 'Damaged'.tr,
        'wrong_item' => 'Wrong item'.tr,
        'not_as_described' => 'Not as described'.tr,
        'missing_parts' => 'Missing parts'.tr,
        'changed_mind' => 'Changed mind'.tr,
        'other' => 'Other'.tr,
        _ => value.replaceAll('_', ' ').capitalizeFirst ?? value,
      };

  static IconData reasonIcon(String value) => switch (value) {
        'damaged' => Icons.broken_image_outlined,
        'wrong_item' => Icons.swap_horiz_rounded,
        'not_as_described' => Icons.report_gmailerrorred_rounded,
        'missing_parts' => Icons.extension_off_outlined,
        'changed_mind' => Icons.sentiment_neutral_rounded,
        _ => Icons.more_horiz_rounded,
      };

  /// What the stock hold on a line means.
  static (String, String)? reservation(String? status) => switch (status) {
        'active' => ('Stock held'.tr, 'info'),
        'committed' => ('Stock committed'.tr, 'success'),
        'released' => ('Stock released'.tr, 'neutral'),
        'expired' => ('Stock hold expired'.tr, 'warning'),
        _ => null,
      };
}

/// Small pill coloured by the API's tone ("● Delivered").
class OrderToneChip extends StatelessWidget {
  final String label;
  final String tone;
  final IconData? icon;
  final bool dense;

  const OrderToneChip({super.key, required this.label, required this.tone, this.icon, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final color = OrderUi.toneColor(tone);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 7.w : 9.w, vertical: dense ? 2.h : 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? Icons.circle, size: icon == null ? 6.sp : 12.sp, color: color),
          UIHelper.horizontalSpace(4.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: dense ? 10.sp : 10.5.sp, fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Muted icon with text, for compact facts ("👤 Rahim · 12 Nov").
class OrderFact extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const OrderFact({super.key, required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColorsTheme.textMutedColor(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.sp, color: c),
        UIHelper.horizontalSpace(4.w),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: c),
          ),
        ),
      ],
    );
  }
}
