import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_dashboard_model.dart';
import 'supplier_dashboard_states.dart';

/// Payables by stage (pending → eligible → settled) as a proportional bar
/// with a legend, then the wallet's available and reserved balances.
class SupplierEarningsCard extends StatelessWidget {
  /// Null when the wallet request failed: shows a retry instead.
  final SupplierWalletModel? wallet;
  final VoidCallback onRetry;

  const SupplierEarningsCard({super.key, required this.wallet, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final wallet = this.wallet;
    if (wallet == null) {
      return SupplierInlineError(message: 'supplier_earnings_error'.tr, onRetry: onRetry);
    }

    final payables = wallet.payables;
    final stages = [
      _Stage('supplier_payable_pending'.tr, 'supplier_payable_pending_hint'.tr, warningYellow, payables.pending),
      _Stage('supplier_payable_eligible'.tr, 'supplier_payable_eligible_hint'.tr, infoBlue, payables.eligible),
      _Stage('supplier_payable_settled'.tr, 'supplier_payable_settled_hint'.tr, successGreen, payables.settled),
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
                      style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'supplier_payables_total'.tr,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                  UIHelper.verticalSpace(2.h),
                  Text(
                    payables.formattedSum,
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          UIHelper.verticalSpace(16.h),
          _StageBar(stages: stages, total: payables.sum),
          UIHelper.verticalSpace(14.h),
          for (final stage in stages) _StageRow(stage: stage),
          UIHelper.verticalSpace(4.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Balance(
                    label: 'supplier_available_balance'.tr,
                    value: (balances?.available ?? SupplierMoney.zero).display,
                  ),
                ),
                Container(width: 1, height: 30.h, color: AppColorsTheme.borderColor(context)),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: _Balance(
                    label: 'supplier_reserved_balance'.tr,
                    value: (balances?.reserved ?? SupplierMoney.zero).display,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stage {
  final String label;
  final String hint;
  final Color color;
  final SupplierMoney? money;

  const _Stage(this.label, this.hint, this.color, this.money);

  double get amount => money?.amount ?? 0;
}

/// One rounded bar split in proportion to each stage; an empty track when
/// there are no payables yet.
class _StageBar extends StatelessWidget {
  final List<_Stage> stages;
  final double total;

  const _StageBar({required this.stages, required this.total});

  @override
  Widget build(BuildContext context) {
    final visible = total > 0 ? stages.where((s) => s.amount > 0).toList() : const <_Stage>[];
    return ClipRRect(
      borderRadius: BorderRadius.circular(6.r),
      child: SizedBox(
        height: 10.h,
        child: visible.isEmpty
            ? ColoredBox(color: AppColorsTheme.innerCardBg(context))
            : Row(
                // Stretch: a ColoredBox without a child is otherwise 0 tall.
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) SizedBox(width: 2.w),
                    Expanded(
                      // At least 1 so a tiny stage still shows a sliver.
                      flex: ((visible[i].amount / total) * 1000).round().clamp(1, 1000),
                      child: ColoredBox(color: visible[i].color),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  final _Stage stage;

  const _StageRow({required this.stage});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(color: stage.color, borderRadius: BorderRadius.circular(3.r)),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                Text(
                  stage.hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5.sp, color: AppColorsTheme.textMutedColor(context)),
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Text(
            (stage.money ?? SupplierMoney.zero).display,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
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

  const _Balance({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMutedColor(context)),
        ),
        UIHelper.verticalSpace(2.h),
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
    );
  }
}
