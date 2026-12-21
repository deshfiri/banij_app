import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';
import 'order_ui.dart';

/// Returns: whether one may be asked for (and until when, or why not),
/// then each return already asked for, with Withdraw while the goods have
/// not come back (`can_cancel`).
class OrderReturnsCard extends StatelessWidget {
  final WebsiteOrderDetail order;
  final bool Function(String id) isBusy;
  final ValueChanged<OrderReturn> onWithdraw;

  const OrderReturnsCard({super.key, required this.order, required this.isBusy, required this.onWithdraw});

  /// Whether there is anything to show.
  static bool hasContent(WebsiteOrderDetail order) =>
      order.returns.isNotEmpty || order.returnable.eligible || order.returnable.refusal != null;

  @override
  Widget build(BuildContext context) {
    final returnable = order.returnable;
    final border = AppColorsTheme.borderColor(context);

    return PartnerSectionCard(
      accentColor: AccentStripCard.accentAt(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (returnable.eligible)
            _Banner(
              icon: Icons.assignment_return_outlined,
              color: successGreen,
              text: returnable.windowClosesAt == null
                  ? 'A return can be asked for on this order.'.tr
                  : '${'Returns are open until'.tr} ${PartnerUi.dateTime(returnable.windowClosesAt)}.',
            )
          else if (returnable.refusal != null)
            _Banner(icon: Icons.block_rounded, color: AppColorsTheme.textMutedColor(context), text: returnable.refusal!),
          for (var i = 0; i < order.returns.length; i++) ...[
            if (i > 0 || returnable.eligible || returnable.refusal != null) Divider(height: 24.h, color: border),
            _ReturnBlock(
              ret: order.returns[i],
              busy: isBusy(order.returns[i].id),
              onWithdraw: order.returns[i].canCancel ? () => onWithdraw(order.returns[i]) : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Banner({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16.sp, color: color),
          UIHelper.horizontalSpace(8.w),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12.sp, height: 1.35, color: AppColorsTheme.textMainColor(context))),
          ),
        ],
      ),
    );
  }
}

class _ReturnBlock extends StatelessWidget {
  final OrderReturn ret;
  final bool busy;
  final VoidCallback? onWithdraw;

  const _ReturnBlock({required this.ret, required this.busy, required this.onWithdraw});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final tone = ret.tone.isNotEmpty ? ret.tone : _toneFor(ret.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                ret.reference == null ? 'Return'.tr : '${'Return'.tr} #${ret.reference}',
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w900, color: main),
              ),
            ),
            if (ret.statusLabel.isNotEmpty) OrderToneChip(label: ret.statusLabel, tone: tone),
          ],
        ),
        UIHelper.verticalSpace(4.h),
        Text(
          [
            if (ret.reason != null) OrderUi.reason(ret.reason!),
            if (ret.requestedAt != null) PartnerUi.date(ret.requestedAt),
          ].join(' · '),
          style: TextStyle(fontSize: 11.5.sp, color: muted),
        ),
        if (ret.lines.isNotEmpty) ...[
          UIHelper.verticalSpace(6.h),
          for (final line in ret.lines)
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: Text('•  $line', style: TextStyle(fontSize: 12.sp, color: main)),
            ),
        ],
        if (ret.note != null) ...[
          UIHelper.verticalSpace(4.h),
          Text('“${ret.note}”', style: TextStyle(fontSize: 12.sp, fontStyle: FontStyle.italic, color: muted)),
        ],
        if (ret.refund != null || onWithdraw != null) ...[
          UIHelper.verticalSpace(8.h),
          Row(
            children: [
              if (ret.refund != null)
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${'Refund'.tr}  ', style: TextStyle(color: muted)),
                      TextSpan(text: ret.refund!.display, style: TextStyle(fontWeight: FontWeight.w900, color: main)),
                    ]),
                    style: TextStyle(fontSize: 12.5.sp),
                  ),
                )
              else
                const Spacer(),
              if (onWithdraw != null)
                PartnerActionButton(label: 'Withdraw'.tr, icon: Icons.undo_rounded, busy: busy, onPressed: onWithdraw),
            ],
          ),
        ],
      ],
    );
  }

  static String _toneFor(String status) {
    if (RegExp('reject|cancel|fail').hasMatch(status)) return 'danger';
    if (RegExp('refund|complete|received|closed').hasMatch(status)) return 'success';
    if (RegExp('request|pending|open').hasMatch(status)) return 'warning';
    return 'info';
  }
}
