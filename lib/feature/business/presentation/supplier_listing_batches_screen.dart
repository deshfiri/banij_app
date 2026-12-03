import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_listing_batch_api.dart';
import '../model/supplier_listing_batch_model.dart';

class SupplierListingBatchesScreen extends StatefulWidget {
  const SupplierListingBatchesScreen({super.key});

  @override
  State<SupplierListingBatchesScreen> createState() =>
      _SupplierListingBatchesScreenState();
}

class _SupplierListingBatchesScreenState
    extends State<SupplierListingBatchesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  List<SupplierListingBatchModel> _batches = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBatches() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final batches = await SupplierListingBatchApi.instance.fetchBatches();
      if (!mounted) return;
      setState(() {
        _batches = batches;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _batches = const [];
        _isLoading = false;
      });
    }
  }

  void _openNewBatch() {
    Navigator.pushNamed(context, Routes.newSupplierListingBatchScreen).then((
      created,
    ) {
      if (created == true && mounted) _loadBatches();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _batches
        .where((batch) => batch.matches(_query))
        .toList(growable: false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_batches_title'.tr,
              subtitle: 'supplier_batches_subtitle'.tr,
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: HeroSearchField(
                controller: _searchController,
                hintText: 'Search batches...'.tr,
                onChanged: (value) => setState(() => _query = value),
                onCleared: () => setState(() => _query = ''),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: _loadBatches,
                child: _isLoading
                    ? const _BatchShimmer()
                    : filtered.isEmpty
                    ? LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: constraints.maxHeight,
                                child: EmptyStateWidget(
                                  icon: Icons.layers_outlined,
                                  message: _query.isEmpty
                                      ? 'No listing batches yet'.tr
                                      : 'No matching batches'.tr,
                                ),
                              ),
                            ),
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            UIHelper.verticalSpace(10.h),
                        itemBuilder: (_, index) =>
                            _BatchCard(batch: filtered[index]),
                      ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openNewBatch,
          tooltip: 'supplier_batches_new'.tr,
          shape: const CircleBorder(),
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 4,
          child: Semantics(
            label: 'supplier_batches_new'.tr,
            button: true,
            child: const Icon(Icons.add_rounded, size: 26),
          ),
        ),
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  final SupplierListingBatchModel batch;

  const _BatchCard({required this.batch});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _batchStatusColor(context, batch);

    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.supplierListingBatchDetailScreen,
          arguments: batch,
        ).then((archived) {
          if (archived == true) {
            context
                .findAncestorStateOfType<_SupplierListingBatchesScreenState>()
                ?._loadBatches();
          }
        });
      },
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isDark
                ? darkCardBorderColor
                : primaryOrange.withValues(alpha: 0.22),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 4.w, color: primaryOrange),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          batch.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                      ),
                      UIHelper.horizontalSpace(8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          batch.statusLabel.isEmpty
                              ? batch.status
                              : batch.statusLabel,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  UIHelper.verticalSpace(10.h),
                  Wrap(
                    spacing: 12.w,
                    runSpacing: 8.h,
                    children: [
                      _BatchMeta(
                        icon: Icons.tag_rounded,
                        label: batch.reference.isEmpty ? '—' : batch.reference,
                      ),
                      _BatchMeta(
                        icon: Icons.inventory_2_outlined,
                        label: batch.products == 1
                            ? 'supplier_batches_product_count_one'.tr
                            : 'supplier_batches_products_count'.trParams({
                                'count': batch.products.toString(),
                              }),
                      ),
                      _BatchMeta(
                        icon: Icons.schedule_rounded,
                        label: batch.updatedAt.isEmpty ? '—' : batch.updatedAt,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _batchStatusColor(BuildContext context, SupplierListingBatchModel batch) {
  switch (batch.statusTone.toLowerCase()) {
    case 'success':
      return successGreen;
    case 'info':
      return infoBlue;
    case 'warning':
      return warningYellow;
    case 'danger':
    case 'error':
      return errorRed;
  }
  final status = batch.status.toLowerCase();
  if (status.contains('review') || status == 'submitted') return infoBlue;
  if (status.contains('approved')) return successGreen;
  if (status.contains('reject') || status == 'closed') return errorRed;
  return AppColorsTheme.textMutedColor(context);
}

class _BatchMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BatchMeta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: primaryOrange),
        UIHelper.horizontalSpace(5.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            color: AppColorsTheme.textMutedColor(context),
          ),
        ),
      ],
    );
  }
}

class _BatchShimmer extends StatelessWidget {
  const _BatchShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
      itemBuilder: (_, _) => Container(
        height: 112.h,
        decoration: BoxDecoration(
          color: AppColorsTheme.innerCardBg(context),
          borderRadius: BorderRadius.circular(18.r),
        ),
      ),
    );
  }
}
