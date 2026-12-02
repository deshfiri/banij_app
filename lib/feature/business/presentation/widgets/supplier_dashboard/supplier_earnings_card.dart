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
          _PayablesPieChart(stages: const [], total: '—'),
        ],
      );
    }

    final payables = wallet.payables;
    final stages = [
      _Stage('supplier_payable_pending'.tr, warningYellow, payables.pending),
      _Stage('supplier_payable_eligible'.tr, infoBlue, payables.eligible),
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
          UIHelper.verticalSpace(16.h),
          _PayablesPieChart(stages: stages, total: payables.formattedSum),
          UIHelper.verticalSpace(16.h),
          GridView.count(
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

/// A compact, professional earnings donut with a real center total.
class _PayablesPieChart extends StatelessWidget {
  final List<_Stage> stages;
  final String total;

  const _PayablesPieChart({required this.stages, required this.total});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visibleStages = stages.where((stage) => stage.amount > 0).toList();
    final hasData = visibleStages.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 420;
        final chartSize = compact
            ? (constraints.maxWidth * 0.58).clamp(126.0, 160.0).toDouble()
            : (constraints.maxWidth * 0.34).clamp(140.0, 170.0).toDouble();
        final donutRadius = compact ? 20.r : 22.r;
        final centerRadius = compact ? 34.r : 38.r;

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
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'supplier_payables_total'.tr,
                                  style: TextStyle(
                                    fontSize: 9.sp,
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
                                    fontSize: 11.sp,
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
                            fontSize: 10.sp,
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

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColorsTheme.cardBg(context)
                    : const Color(0xFFFDFBF9),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF374151)
                      : primaryOrange.withValues(alpha: 0.16),
                  width: 1.w,
                ),
              ),
              child: compact
                  ? Column(
                      children: [chart, UIHelper.verticalSpace(10.h), legend],
                    )
                  : Row(
                      children: [
                        chart,
                        UIHelper.horizontalSpace(16.w),
                        Expanded(child: legend),
                      ],
                    ),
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
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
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
          UIHelper.horizontalSpace(8.w),
          Expanded(
            child: Text(
              stage.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Flexible(
            child: Text(
              (stage.money ?? SupplierMoney.zero).display,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11.5.sp,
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
