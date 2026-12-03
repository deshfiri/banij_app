import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_dashboard_api.dart';
import '../model/supplier_payable_model.dart';

class SupplierPayablesScreen extends StatefulWidget {
  const SupplierPayablesScreen({super.key});

  @override
  State<SupplierPayablesScreen> createState() => _SupplierPayablesScreenState();
}

class _SupplierPayablesScreenState extends State<SupplierPayablesScreen> {
  List<SupplierPayableModel> _items = const [];
  List<SupplierPayableStatusModel> _statuses = const [];
  String _selectedStatus = '';
  String? _error;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  bool _loadMoreFailed = false;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch({String? status, bool showLoader = true}) async {
    final nextStatus = status ?? _selectedStatus;
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
        _selectedStatus = nextStatus;
      });
    }

    try {
      final result = await SupplierDashboardApi.instance.fetchPayables(
        status: nextStatus.isEmpty ? null : nextStatus,
        page: 1,
      );
      if (!mounted) return;
      setState(() {
        _items = result.items;
        if (result.statuses.isNotEmpty) _statuses = result.statuses;
        _hasMore = result.hasMore;
        _page = result.currentPage ?? 1;
        _loadMoreFailed = false;
        _error = null;
      });
    } catch (error) {
      debugPrint('Supplier payables request failed: $error');
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted && showLoader) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final nextPage = _page + 1;
      final result = await SupplierDashboardApi.instance.fetchPayables(
        status: _selectedStatus.isEmpty ? null : _selectedStatus,
        page: nextPage,
      );
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...result.items];
        _hasMore = result.hasMore;
        _page = result.currentPage ?? nextPage;
      });
    } catch (error) {
      debugPrint('Loading more supplier payables failed: $error');
      if (mounted) setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_payables'.tr,
              subtitle: 'supplier_payables_subtitle'.tr,
            ),
            if (_statuses.isNotEmpty) ...[
              UIHelper.verticalSpace(12.h),
              _buildStatusFilters(context),
            ],
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _fetch(showLoader: false),
                child: _buildPayablesList(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilters(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,
        children: [
          _StatusFilterChip(
            label: 'supplier_payables_all'.tr,
            selected: _selectedStatus.isEmpty,
            onTap: () => _fetch(status: ''),
          ),
          for (final status in _statuses)
            Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: _StatusFilterChip(
                label: status.label,
                selected: _selectedStatus == status.value,
                onTap: () => _fetch(status: status.value),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPayablesList(BuildContext context) {
    if (_isLoading && _items.isEmpty) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        itemCount: 4,
        separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
        itemBuilder: (_, _) => const _PayableShimmer(),
      );
    }

    if (_error != null && _items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 280.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_payables_load_error'.tr,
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
      );
    }

    if (_items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 280.h,
            child: EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              message: 'supplier_payables_empty'.tr,
            ),
          ),
        ],
      );
    }

    final showFooter = _hasMore || _isLoadingMore || _loadMoreFailed;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
      itemCount: _items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          return _LoadMorePayables(
            isLoading: _isLoadingMore,
            failed: _loadMoreFailed,
            onTap: _loadMore,
          );
        }
        return _SupplierPayableTile(payable: _items[index]);
      },
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : AppColorsTheme.textMainColor(context),
      ),
      selectedColor: primaryOrange,
      backgroundColor: AppColorsTheme.cardBg(context),
      side: BorderSide(
        color: selected ? primaryOrange : AppColorsTheme.borderColor(context),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.symmetric(horizontal: 5.w),
    );
  }
}

class _SupplierPayableTile extends StatelessWidget {
  final SupplierPayableModel payable;

  const _SupplierPayableTile({required this.payable});

  @override
  Widget build(BuildContext context) {
    final tone = _payableToneColor(context, payable.statusTone);
    final amount = payable.netAmount?.display ?? '—';

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          Routes.supplierPayableDetailScreen,
          arguments: payable.id.isNotEmpty ? payable.id : payable.reference,
        ),
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColorsTheme.borderColor(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      payable.productName.isEmpty
                          ? 'supplier_payable_item'.tr
                          : payable.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  _StatusBadge(
                    label: payable.statusLabel.isEmpty
                        ? payable.status
                        : payable.statusLabel,
                    color: tone,
                  ),
                ],
              ),
              if (payable.variantLabel.isNotEmpty) ...[
                UIHelper.verticalSpace(3.h),
                Text(
                  payable.variantLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
              UIHelper.verticalSpace(10.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PayableMetaLine(
                          label: 'supplier_payable_reference'.tr,
                          value: payable.reference,
                        ),
                        if (payable.orderReference.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          _PayableMetaLine(
                            label: 'supplier_payable_order'.tr,
                            value: payable.orderReference,
                          ),
                        ],
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amount,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: primaryOrange,
                        ),
                      ),
                      Text(
                        'supplier_payable_net'.tr,
                        style: TextStyle(
                          fontSize: 9.5.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              UIHelper.verticalSpace(8.h),
              Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 14.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                  UIHelper.horizontalSpace(5.w),
                  Text(
                    '${'supplier_payable_quantity'.tr}: ${payable.quantity}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PayableMetaLine extends StatelessWidget {
  final String label;
  final String value;

  const _PayableMetaLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Text(
      '$label: $value',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.sp,
        color: AppColorsTheme.textMutedColor(context),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.36)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _LoadMorePayables extends StatelessWidget {
  final bool isLoading;
  final bool failed;
  final VoidCallback onTap;

  const _LoadMorePayables({
    required this.isLoading,
    required this.failed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: isLoading
            ? SizedBox(
                width: 16.w,
                height: 16.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(failed ? Icons.refresh_rounded : Icons.expand_more_rounded),
        label: Text(failed ? 'Retry'.tr : 'supplier_payables_load_more'.tr),
      ),
    );
  }
}

class _PayableShimmer extends StatelessWidget {
  const _PayableShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 142.h,
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(18.r),
      ),
    );
  }
}

Color _payableToneColor(BuildContext context, String tone) {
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
