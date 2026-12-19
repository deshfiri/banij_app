import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/model/supplier_dashboard_model.dart';

/// One payable stage on the Payables screen: API value, label, colour and
/// icon (the same colours as the dashboard's earnings chart).
class SupplierPayableStage {
  final String value;
  final String labelKey;
  final Color color;
  final IconData icon;

  const SupplierPayableStage(this.value, this.labelKey, this.color, this.icon);

  static const all = [
    SupplierPayableStage('pending', 'supplier_payable_pending', warningYellow, Icons.schedule_rounded),
    SupplierPayableStage('eligible', 'supplier_payable_eligible', primaryOrange, Icons.event_available_rounded),
    SupplierPayableStage('settled', 'supplier_payable_settled', successGreen, Icons.task_alt_rounded),
  ];

  static SupplierPayableStage? of(String value) {
    for (final stage in all) {
      if (stage.value == value) return stage;
    }
    return null;
  }
}

/// Pending, Eligible and Settled side by side with their real totals ("—"
/// until loaded or when the totals failed). Tapping a card filters the list
/// to that stage; tapping the selected card again shows all.
class SupplierPayableTotalCards extends StatelessWidget {
  /// Total of a stage value, null when unknown.
  final SupplierMoney? Function(String stage) totalFor;

  /// Selected stage value; empty when the list shows all payables.
  final String selected;
  final ValueChanged<String> onSelect;

  const SupplierPayableTotalCards({
    super.key,
    required this.totalFor,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const stages = SupplierPayableStage.all;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stages.length; i++) ...[
            if (i > 0) UIHelper.horizontalSpace(10.w),
            Expanded(
              child: _TotalCard(
                stage: stages[i],
                total: totalFor(stages[i].value),
                selected: selected == stages[i].value,
                onTap: () => onSelect(stages[i].value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  final SupplierPayableStage stage;
  final SupplierMoney? total;
  final bool selected;
  final VoidCallback onTap;

  const _TotalCard({required this.stage, required this.total, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = stage.color;
    final base = AppColorsTheme.cardBg(context);
    final radius = BorderRadius.circular(16.r);
    final total = this.total;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: color.withValues(alpha: 0.14),
          highlightColor: color.withValues(alpha: 0.06),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: EdgeInsets.fromLTRB(11.w, 12.h, 9.w, 12.h),
            decoration: BoxDecoration(
              color: selected ? Color.alphaBlend(color.withValues(alpha: isDark ? 0.22 : 0.12), base) : base,
              borderRadius: radius,
              border: Border.all(
                color: selected ? color : (isDark ? darkCardBorderColor : color.withValues(alpha: 0.25)),
                // Same width either way, so selecting does not shift the content.
                width: 1.5.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black.withValues(alpha: 0.22) : color.withValues(alpha: selected ? 0.18 : 0.07),
                  blurRadius: 10.r,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Icon(stage.icon, size: 16.sp, color: color),
                    ),
                    const Spacer(),
                    if (selected) Icon(Icons.check_rounded, size: 16.sp, color: color),
                  ],
                ),
                UIHelper.verticalSpace(10.h),
                Text(
                  stage.labelKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: selected ? color : AppColorsTheme.textMutedColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    total?.display ?? '—',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                      color: total == null ? AppColorsTheme.textMutedColor(context) : AppColorsTheme.textMainColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The stage the list is filtered to, as a pill with a close button that
/// shows all payables again.
class SupplierPayableFilterPill extends StatelessWidget {
  final SupplierPayableStage stage;
  final VoidCallback onClear;

  const SupplierPayableFilterPill({super.key, required this.stage, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = stage.color;

    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: Color.alphaBlend(color.withValues(alpha: isDark ? 0.20 : 0.10), AppColorsTheme.cardBg(context)),
        shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.4))),
        child: InkWell(
          onTap: onClear,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(10.w, 6.h, 8.w, 6.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                UIHelper.horizontalSpace(6.w),
                Flexible(
                  child: Text(
                    stage.labelKey.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: color),
                  ),
                ),
                UIHelper.horizontalSpace(6.w),
                Icon(
                  Icons.close_rounded,
                  size: 15.sp,
                  color: color,
                  semanticLabel: 'supplier_payables_all'.tr,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
