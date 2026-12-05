import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';
import 'supplier_dashboard_states.dart';

/// Payables by stage as a pie chart, then available and reserved balances.
class SupplierEarningsCard extends StatelessWidget {
  /// Null when the wallet request failed: shows a retry instead.
  final SupplierWalletModel? wallet;
  final VoidCallback onRetry;

  const SupplierEarningsCard({
    super.key,
    required this.wallet,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final wallet = this.wallet;
    if (wallet == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SupplierInlineError(
            message: 'supplier_earnings_error'.tr,
            onRetry: onRetry,
          ),
          UIHelper.verticalSpace(12.h),
          _PayablesPieChart(
            stages: [
              _Stage(
                'supplier_payable_pending'.tr,
                warningYellow,
                const SupplierMoney(amount: 1200, formatted: '৳1,200'),
              ),
              _Stage(
                'supplier_payable_eligible'.tr,
                primaryOrange,
                const SupplierMoney(amount: 2800, formatted: '৳2,800'),
              ),
              _Stage(
                'supplier_payable_settled'.tr,
                successGreen,
                const SupplierMoney(amount: 2200, formatted: '৳2,200'),
              ),
            ],
            total: '৳6,200',
            isPreview: true,
          ),
        ],
      );
    }

    final payables = wallet.payables;
    final stages = [
      _Stage('supplier_payable_pending'.tr, warningYellow, payables.pending),
      _Stage('supplier_payable_eligible'.tr, primaryOrange, payables.eligible),
      _Stage('supplier_payable_settled'.tr, successGreen, payables.settled),
    ];
    final balances = wallet.balances;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: DashboardCardDecoration.of(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'supplier_payables'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      'supplier_payables_subtitle'.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          _PayablesPieChart(stages: stages, total: payables.formattedSum),
          UIHelper.verticalSpace(16.h),
          GridView.count(
            padding: EdgeInsets.zero,

            crossAxisCount: 2,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            childAspectRatio: 1.75,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _Balance(
                label: 'supplier_available_balance'.tr,
                value: (balances?.available ?? SupplierMoney.zero).display,
                icon: Icons.account_balance_wallet_outlined,
                color: primaryOrange,
              ),
              _Balance(
                label: 'supplier_reserved_balance'.tr,
                value: (balances?.reserved ?? SupplierMoney.zero).display,
                icon: Icons.lock_clock_outlined,
                color: infoBlue,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stage {
  final String label;
  final Color color;
  final SupplierMoney? money;

  const _Stage(this.label, this.color, this.money);

  double get amount => money?.amount ?? 0;
}

/// The earnings donut (filling its box, with the total in the middle) beside
/// its legend, so the card stays short while the chart stays large. Stacks
/// only on very narrow widths. Boxed in its own surface when shown alone
/// ([isPreview], below the wallet error).
class _PayablesPieChart extends StatelessWidget {
  final List<_Stage> stages;
  final String total;
  final bool isPreview;

  const _PayablesPieChart({
    required this.stages,
    required this.total,
    this.isPreview = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visibleStages = stages.where((stage) => stage.amount > 0).toList();
    final hasData = visibleStages.isNotEmpty;
    final hasPreview = isPreview && hasData;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= 240;
        final chartSize = sideBySide
            ? (constraints.maxWidth * 0.5).clamp(130.0, 170.0).toDouble()
            : (constraints.maxWidth * 0.75).clamp(130.0, 170.0).toDouble();
        // Ring and hole sized from the box, so the donut fills it.
        final donutRadius = chartSize * 0.15;
        final centerRadius = chartSize * 0.33;

        final chartSlices = !hasData
            ? [
                PieChartSectionData(
                  value: 1,
                  color: isDark
                      ? const Color(0xFF3A3C56)
                      : const Color(0xFFE8ECF2),
                  radius: donutRadius,
                  showTitle: false,
                ),
              ]
            : [
                for (final stage in visibleStages)
                  PieChartSectionData(
                    value: stage.amount,
                    color: stage.color,
                    radius: donutRadius,
                    showTitle: false,
                  ),
              ];

        final chart = SizedBox(
          width: chartSize,
          height: chartSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sectionsSpace: hasData ? 3 : 0,
                  centerSpaceRadius: centerRadius,
                  pieTouchData: PieTouchData(enabled: false),
                  sections: chartSlices,
                ),
                swapAnimationDuration: const Duration(milliseconds: 650),
                swapAnimationCurve: Curves.easeOutCubic,
              ),
              Container(
                width: centerRadius * 1.65,
                height: centerRadius * 1.65,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.18 : 0.06,
                      ),
                      blurRadius: 6.r,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: hasData
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  hasPreview
                                      ? 'Preview'
                                      : 'supplier_payables_total'.tr,
                                  style: TextStyle(
                                    fontSize: 9.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColorsTheme.textMutedColor(
                                      context,
                                    ),
                                  ),
                                ),
                                Text(
                                  total,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    height: 1.15,
                                    fontWeight: FontWeight.w900,
                                    color: AppColorsTheme.textMainColor(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Text(
                          'no_earnings_yet'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.sp,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColorsTheme.textMutedColor(context),
                          ),
                        ),
                ),
              ),
            ],
          ),
        );

        final legend = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final stage in stages) _StageLegendRow(stage: stage)],
        );

        final content = sideBySide
            ? Row(
                children: [
                  chart,
                  UIHelper.horizontalSpace(14.w),
                  Expanded(child: legend),
                ],
              )
            : Column(
                children: [chart, UIHelper.verticalSpace(10.h), legend],
              );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: !isPreview
                ? content
                : Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColorsTheme.cardBg(context)
                          : const Color(0xFFFFFCFA),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF374151)
                            : primaryOrange.withValues(alpha: 0.20),
                        width: 1.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryOrange.withValues(
                            alpha: isDark ? 0.05 : 0.045,
                          ),
                          blurRadius: 12.r,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: content,
                  ),
          ),
        );
      },
    );
  }
}

class _StageLegendRow extends StatelessWidget {
  final _Stage stage;

  const _StageLegendRow({required this.stage});

  @override
  Widget build(BuildContext context) {
    final indent = 18.w;

    // Dot and stage name, the amount underneath (fits beside the donut).
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: stage.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: stage.color.withValues(alpha: 0.4),
                      blurRadius: 4.r,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
              SizedBox(width: indent - 10.w),
              Expanded(
                child: Text(
                  stage.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(2.h),
          Padding(
            padding: EdgeInsets.only(left: indent),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                (stage.money ?? SupplierMoney.zero).display,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _Balance({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: isDark
            ? AppColorsTheme.innerCardBg(context)
            : const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark
              ? const Color(0xFF374151)
              : primaryOrange.withValues(alpha: 0.22),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 15.sp, color: color),
              UIHelper.horizontalSpace(5.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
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
              style: TextStyle(
                fontSize: 14.sp,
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
