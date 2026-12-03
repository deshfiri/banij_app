import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_dashboard_api.dart';
import '../model/supplier_payable_model.dart';

class SupplierPayableDetailScreen extends StatefulWidget {
  final String payableId;

  const SupplierPayableDetailScreen({super.key, required this.payableId});

  @override
  State<SupplierPayableDetailScreen> createState() =>
      _SupplierPayableDetailScreenState();
}

class _SupplierPayableDetailScreenState
    extends State<SupplierPayableDetailScreen> {
  SupplierPayableModel? _payable;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final payable = await SupplierDashboardApi.instance.fetchPayable(
        widget.payableId,
      );
      if (mounted) {
        setState(() {
          _payable = payable;
          _error = null;
        });
      }
    } catch (error) {
      debugPrint('Supplier payable detail request failed: $error');
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final payable = _payable;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: payable?.productName.isNotEmpty == true
                  ? payable!.productName
                  : 'supplier_payable_detail'.tr,
              subtitle: payable?.reference.isNotEmpty == true
                  ? payable!.reference
                  : widget.payableId,
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _fetch(showLoader: false),
                child: _isLoading && payable == null
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(20.w),
                        children: const [
                          _PayableDetailShimmer(),
                          _PayableDetailShimmer(),
                        ],
                      )
                    : _error != null && payable == null
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(24.w),
                        children: [
                          SizedBox(
                            height: 260.h,
                            child: EmptyStateWidget(
                              icon: Icons.error_outline_rounded,
                              message: 'supplier_payable_detail_error'.tr,
                              subtitle: _error,
                            ),
                          ),
                          Center(
                            child: TextButton.icon(
                              onPressed: () => _fetch(),
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text('Retry'.tr),
                            ),
                          ),
                        ],
                      )
                    : payable == null
                    ? const SizedBox.shrink()
                    : _SupplierPayableDetailBody(payable: payable),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupplierPayableDetailBody extends StatelessWidget {
  final SupplierPayableModel payable;

  const _SupplierPayableDetailBody({required this.payable});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(context, payable.statusTone);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        Container(
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColorsTheme.heroGradient(context),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withValues(alpha: 0.16),
                blurRadius: 14.r,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'supplier_payable_net'.tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                  _PayableStatusBadge(
                    label: payable.statusLabel.isEmpty
                        ? payable.status
                        : payable.statusLabel,
                    color: statusColor,
                  ),
                ],
              ),
              UIHelper.verticalSpace(6.h),
              Text(
                payable.netAmount?.display ?? '—',
                style: TextStyle(
                  fontSize: 27.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              if (payable.reference.isNotEmpty) ...[
                UIHelper.verticalSpace(5.h),
                Text(
                  '${'supplier_payable_reference'.tr}: ${payable.reference}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ],
          ),
        ),
        UIHelper.verticalSpace(14.h),
        _PayableDetailSection(
          title: 'supplier_payable_product_details'.tr,
          icon: Icons.inventory_2_outlined,
          rows: [
            _DetailRow('supplier_payable_order'.tr, payable.orderReference),
            _DetailRow('supplier_payable_product'.tr, payable.productName),
            _DetailRow('supplier_payable_variant'.tr, payable.variantLabel),
            _DetailRow(
              'supplier_payable_quantity'.tr,
              payable.quantity.toString(),
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        _PayableDetailSection(
          title: 'supplier_payable_amount_breakdown'.tr,
          icon: Icons.payments_outlined,
          rows: [
            _DetailRow(
              'supplier_payable_supplier_rate'.tr,
              payable.supplierRate?.display ?? '',
            ),
            _DetailRow(
              'supplier_payable_gross'.tr,
              payable.grossAmount?.display ?? '',
            ),
            _DetailRow(
              'supplier_payable_net'.tr,
              payable.netAmount?.display ?? '',
              emphasize: true,
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        _PayableDetailSection(
          title: 'supplier_payable_timeline'.tr,
          icon: Icons.timeline_rounded,
          rows: [
            _DetailRow(
              'supplier_payable_created'.tr,
              _formatDate(payable.createdAt),
            ),
            _DetailRow(
              'supplier_payable_delivered'.tr,
              _formatDate(payable.deliveredAt),
            ),
            _DetailRow(
              'supplier_payable_payment_settled'.tr,
              _formatDate(payable.paymentSettledAt),
            ),
            _DetailRow(
              'supplier_payable_eligible_at'.tr,
              _formatDate(payable.eligibleAt),
            ),
            _DetailRow(
              'supplier_payable_settled_at'.tr,
              _formatDate(payable.settledAt),
            ),
            _DetailRow(
              'supplier_payable_settlement_reference'.tr,
              payable.settlementReference,
            ),
          ],
        ),
        if (payable.reversals.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          _PayableDetailSection(
            title: 'supplier_payable_reversals'.tr,
            icon: Icons.undo_rounded,
            child: Column(
              children: [
                for (var index = 0; index < payable.reversals.length; index++)
                  _ReversalTile(
                    reversal: payable.reversals[index],
                    showDivider: index < payable.reversals.length - 1,
                  ),
              ],
            ),
          ),
        ],
        if (payable.history.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          _PayableDetailSection(
            title: 'supplier_payable_history'.tr,
            icon: Icons.history_rounded,
            child: Column(
              children: [
                for (var index = 0; index < payable.history.length; index++)
                  _HistoryTile(
                    history: payable.history[index],
                    isLast: index == payable.history.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PayableDetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_DetailRow>? rows;
  final Widget? child;

  const _PayableDetailSection({
    required this.title,
    required this.icon,
    this.rows,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          if (rows != null)
            for (var index = 0; index < rows!.length; index++) ...[
              if (rows![index].value.isNotEmpty)
                _PayableInfoRow(row: rows![index]),
              if (index < rows!.length - 1 &&
                  rows![index].value.isNotEmpty &&
                  rows![index + 1].value.isNotEmpty)
                UIHelper.verticalSpace(10.h),
            ],
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _DetailRow {
  final String label;
  final String value;
  final bool emphasize;

  const _DetailRow(this.label, this.value, {this.emphasize = false});
}

class _PayableInfoRow extends StatelessWidget {
  final _DetailRow row;

  const _PayableInfoRow({required this.row});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            row.label,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
        ),
        UIHelper.horizontalSpace(12.w),
        Flexible(
          child: Text(
            row.value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              color: row.emphasize
                  ? primaryOrange
                  : AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReversalTile extends StatelessWidget {
  final SupplierPayableReversalModel reversal;
  final bool showDivider;

  const _ReversalTile({required this.reversal, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: showDivider ? 12.h : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PayableInfoRow(
            row: _DetailRow(
              'supplier_payable_reversal_amount'.tr,
              reversal.amount?.display ?? '—',
              emphasize: true,
            ),
          ),
          if (reversal.quantity > 0) ...[
            UIHelper.verticalSpace(8.h),
            _PayableInfoRow(
              row: _DetailRow(
                'supplier_payable_quantity'.tr,
                reversal.quantity.toString(),
              ),
            ),
          ],
          if (reversal.reason.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            _PayableInfoRow(
              row: _DetailRow('supplier_payable_reason'.tr, reversal.reason),
            ),
          ],
          if (reversal.walletReference.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            _PayableInfoRow(
              row: _DetailRow(
                'supplier_payable_wallet_reference'.tr,
                reversal.walletReference,
              ),
            ),
          ],
          if (reversal.createdAt.isNotEmpty) ...[
            UIHelper.verticalSpace(8.h),
            _PayableInfoRow(
              row: _DetailRow(
                'supplier_payable_created'.tr,
                _formatDate(reversal.createdAt),
              ),
            ),
          ],
          if (showDivider) ...[
            UIHelper.verticalSpace(12.h),
            Divider(height: 1, color: AppColorsTheme.borderColor(context)),
          ],
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final SupplierPayableHistoryModel history;
  final bool isLast;

  const _HistoryTile({required this.history, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final transition = [
      history.previousStatus,
      history.newStatus,
    ].where((status) => status.isNotEmpty).join(' → ');

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 3.h),
            child: Icon(
              Icons.circle,
              size: 9.sp,
              color: isLast ? primaryOrange : infoBlue,
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transition.isEmpty ? '—' : transition,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (history.reason.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Text(
                    history.reason,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
                if (history.changedAt.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Text(
                    _formatDate(history.changedAt),
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PayableStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _PayableStatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _PayableDetailShimmer extends StatelessWidget {
  const _PayableDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130.h,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(18.r),
      ),
    );
  }
}

Color _statusColor(BuildContext context, String tone) {
  switch (tone.toLowerCase()) {
    case 'success':
    case 'positive':
    case 'settled':
      return successGreen;
    case 'warning':
    case 'pending':
      return warningYellow;
    case 'danger':
    case 'error':
    case 'negative':
      return errorRed;
    case 'info':
      return infoBlue;
    default:
      return AppColorsTheme.textMutedColor(context);
  }
}

String _formatDate(String value) {
  if (value.isEmpty) return '';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  return DateFormat('d MMM yyyy, h:mm a').format(date.toLocal());
}
