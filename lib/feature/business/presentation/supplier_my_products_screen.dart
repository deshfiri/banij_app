import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/supplier_offer_model.dart';
import 'controllers/supplier_offers_controller.dart';

class SupplierMyProductsScreen extends StatelessWidget {
  const SupplierMyProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SupplierOffersController()..refresh(),
      child: const _SupplierMyProductsView(),
    );
  }
}

class _SupplierMyProductsView extends StatefulWidget {
  const _SupplierMyProductsView();

  @override
  State<_SupplierMyProductsView> createState() =>
      _SupplierMyProductsViewState();
}

class _SupplierMyProductsViewState extends State<_SupplierMyProductsView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNearEnd);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_loadMoreWhenNearEnd)
      ..dispose();
    super.dispose();
  }

  void _loadMoreWhenNearEnd() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 280) {
      context.read<SupplierOffersController>().loadMore();
    }
  }

  void _setSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
      () => context.read<SupplierOffersController>().setSearch(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierOffersController>();
    final offers = controller.visibleOffers;
    final preferredCount = controller.offers
        .where((offer) => offer.isPreferred)
        .length;
    final stockCount = controller.offers.fold<int>(
      0,
      (sum, offer) => sum + offer.availableQuantity,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_op_products'.tr,
              subtitle: 'supplier_my_products_subtitle'.tr,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 0),
              child: HeroSearchField(
                controller: _searchController,
                hintText: 'supplier_my_products_search'.tr,
                onChanged: _setSearch,
                onCleared: () {
                  _searchDebounce?.cancel();
                  controller.setSearch('');
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
              child: _ProductsSummaryCard(
                productCount: controller.offers.length,
                preferredCount: preferredCount,
                availableUnits: stockCount,
                isLoading: controller.isLoading && controller.offers.isEmpty,
              ),
            ),
            SizedBox(
              height: 48.h,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 2.h),
                scrollDirection: Axis.horizontal,
                children: [
                  _ProductFilterChip(
                    label: 'supplier_my_products_all'.tr,
                    selected: controller.filter == SupplierOfferFilter.all,
                    onTap: () => controller.setFilter(SupplierOfferFilter.all),
                  ),
                  _ProductFilterChip(
                    label: 'supplier_my_products_active'.tr,
                    selected: controller.filter == SupplierOfferFilter.active,
                    onTap: () =>
                        controller.setFilter(SupplierOfferFilter.active),
                  ),
                  _ProductFilterChip(
                    label: 'supplier_my_products_inactive'.tr,
                    selected:
                        controller.filter == SupplierOfferFilter.inactive,
                    onTap: () =>
                        controller.setFilter(SupplierOfferFilter.inactive),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: controller.refresh,
                child: _buildOfferList(context, controller, offers),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferList(
    BuildContext context,
    SupplierOffersController controller,
    List<SupplierOfferModel> offers,
  ) {
    if (controller.isLoading && controller.offers.isEmpty) {
      return ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
        itemCount: 4,
        separatorBuilder: (_, _) => UIHelper.verticalSpace(12.h),
        itemBuilder: (_, _) => const _OfferCardShimmer(),
      );
    }

    if (controller.error != null && controller.offers.isEmpty) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_my_products_error'.tr,
              subtitle: controller.error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: controller.refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ],
      );
    }

    if (offers.isEmpty) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              message: controller.search.isEmpty &&
                      controller.filter == SupplierOfferFilter.all
                  ? 'supplier_my_products_empty'.tr
                  : 'supplier_my_products_no_match'.tr,
            ),
          ),
        ],
      );
    }

    final showFooter = controller.hasMore || controller.error != null;
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
      itemCount: offers.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(12.h),
      itemBuilder: (context, index) {
        if (index >= offers.length) {
          return _OfferListFooter(
            isLoading: controller.isLoadingMore,
            failed: controller.error != null,
            onTap: controller.error != null
                ? controller.refresh
                : controller.loadMore,
          );
        }
        return _SupplierOfferCard(offer: offers[index]);
      },
    );
  }
}

class _ProductsSummaryCard extends StatelessWidget {
  final int productCount;
  final int preferredCount;
  final int availableUnits;
  final bool isLoading;

  const _ProductsSummaryCard({
    required this.productCount,
    required this.preferredCount,
    required this.availableUnits,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.heroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.15),
            blurRadius: 12.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _ProductSummaryMetric(
              label: 'supplier_my_products_count'.tr,
              value: isLoading ? '—' : '$productCount',
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _ProductSummaryMetric(
              label: 'supplier_my_products_preferred'.tr,
              value: isLoading ? '—' : '$preferredCount',
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _ProductSummaryMetric(
              label: 'supplier_stock_available'.tr,
              value: isLoading ? '—' : '$availableUnits',
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() => Container(
    width: 1,
    height: 34.h,
    margin: EdgeInsets.symmetric(horizontal: 8.w),
    color: Colors.white.withValues(alpha: 0.28),
  );
}

class _ProductSummaryMetric extends StatelessWidget {
  final String label;
  final String value;

  const _ProductSummaryMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9.5.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
      ],
    );
  }
}

class _ProductFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ProductFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w700,
          color: selected
              ? Colors.white
              : AppColorsTheme.textMainColor(context),
        ),
        selectedColor: primaryOrange,
        backgroundColor: AppColorsTheme.cardBg(context),
        side: BorderSide(
          color: selected ? primaryOrange : AppColorsTheme.borderColor(context),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _SupplierOfferCard extends StatelessWidget {
  final SupplierOfferModel offer;

  const _SupplierOfferCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final statusColor = _offerStatusColor(context, offer.status);
    final hasStock = offer.availableQuantity > 0;

    return Material(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          Routes.supplierOfferDetailScreen,
          arguments: offer.id,
        ),
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: offer.isPreferred
                  ? primaryOrange.withValues(alpha: 0.48)
                  : AppColorsTheme.borderColor(context),
            ),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withValues(alpha: 0.045),
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OfferImage(imageUrl: offer.image),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.productName.isEmpty
                              ? 'supplier_my_products_product'.tr
                              : offer.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                        UIHelper.verticalSpace(5.h),
                        Text(
                          offer.reference,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorsTheme.textMutedColor(context),
                          ),
                        ),
                        if (offer.bpc.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          Text(
                            '${'supplier_offer_bpc'.tr}: ${offer.bpc}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColorsTheme.textMutedColor(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(7.w),
                  _OfferStatusBadge(
                    label: offer.statusLabel.isEmpty
                        ? offer.status
                        : offer.statusLabel,
                    color: statusColor,
                  ),
                ],
              ),
              if (offer.isPreferred) ...[
                UIHelper.verticalSpace(10.h),
                _PreferredBadge(),
              ],
              UIHelper.verticalSpace(12.h),
              Divider(height: 1, color: AppColorsTheme.borderColor(context)),
              UIHelper.verticalSpace(11.h),
              Row(
                children: [
                  Expanded(
                    child: _OfferMeta(
                      icon: Icons.sell_outlined,
                      label: offer.variantLabel.isEmpty
                          ? offer.variantSku
                          : offer.variantLabel,
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  _OfferMeta(
                    icon: Icons.inventory_2_outlined,
                    label: '${offer.availableQuantity}',
                    tone: hasStock ? successGreen : warningYellow,
                  ),
                ],
              ),
              UIHelper.verticalSpace(10.h),
              Row(
                children: [
                  Expanded(
                    child: _OfferMeta(
                      icon: Icons.local_shipping_outlined,
                      label: offer.supplyModeLabel,
                    ),
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Text(
                    offer.supplierRate?.display ?? '—',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: primaryOrange,
                    ),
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

class _OfferImage extends StatelessWidget {
  final String imageUrl;

  const _OfferImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 58.w,
        height: 58.w,
        color: primaryOrange.withValues(alpha: 0.1),
        child: imageUrl.isEmpty
            ? Icon(
                Icons.inventory_2_outlined,
                size: 26.sp,
                color: primaryOrange,
              )
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => Icon(
                  Icons.inventory_2_outlined,
                  size: 26.sp,
                  color: primaryOrange,
                ),
                errorWidget: (_, _, _) => Icon(
                  Icons.inventory_2_outlined,
                  size: 26.sp,
                  color: primaryOrange,
                ),
              ),
      ),
    );
  }
}

class _OfferMeta extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? tone;

  const _OfferMeta({
    required this.icon,
    required this.label,
    this.tone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14.sp,
          color: tone ?? AppColorsTheme.textMutedColor(context),
        ),
        UIHelper.horizontalSpace(5.w),
        Flexible(
          child: Text(
            label.isEmpty ? '—' : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: tone ?? AppColorsTheme.textMutedColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfferStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _OfferStatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 100.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _PreferredBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 12.sp, color: primaryOrange),
          UIHelper.horizontalSpace(4.w),
          Text(
            'supplier_my_products_preferred'.tr,
            style: TextStyle(
              fontSize: 9.sp,
              fontWeight: FontWeight.w800,
              color: primaryOrange,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferListFooter extends StatelessWidget {
  final bool isLoading;
  final bool failed;
  final VoidCallback onTap;

  const _OfferListFooter({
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
        label: Text(
          failed ? 'Retry'.tr : 'supplier_my_products_load_more'.tr,
        ),
      ),
    );
  }
}

class _OfferCardShimmer extends StatelessWidget {
  const _OfferCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 174.h,
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(20.r),
      ),
    );
  }
}

Color _offerStatusColor(BuildContext context, String status) {
  switch (status.toLowerCase()) {
    case 'active':
      return successGreen;
    case 'pending':
    case 'under_review':
      return warningYellow;
    case 'rejected':
    case 'inactive':
      return errorRed;
    default:
      return AppColorsTheme.textMutedColor(context);
  }
}
