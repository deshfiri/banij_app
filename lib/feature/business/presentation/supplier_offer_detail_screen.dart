import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/supplier_offer_model.dart';
import 'controllers/supplier_offers_controller.dart';

class SupplierOfferDetailScreen extends StatelessWidget {
  final String offerId;

  const SupplierOfferDetailScreen({super.key, required this.offerId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SupplierOfferDetailController(offerId)..load(),
      child: const _SupplierOfferDetailView(),
    );
  }
}

class _SupplierOfferDetailView extends StatelessWidget {
  const _SupplierOfferDetailView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierOfferDetailController>();
    final offer = controller.offer;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: offer?.productName.isNotEmpty == true
                  ? offer!.productName
                  : 'supplier_offer_detail'.tr,
              subtitle: offer?.reference.isNotEmpty == true
                  ? offer!.reference
                  : 'supplier_offer_detail_subtitle'.tr,
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: controller.load,
                child: controller.isLoading && offer == null
                    ? _loadingList()
                    : controller.error != null && offer == null
                    ? _errorList(context, controller)
                    : offer == null
                    ? _emptyList()
                    : _offerDetails(offer),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingList() => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsets.all(20.w),
    children: const [_OfferDetailShimmer(), _OfferDetailShimmer()],
  );

  Widget _errorList(
    BuildContext context,
    SupplierOfferDetailController controller,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(24.w),
      children: [
        SizedBox(
          height: 260.h,
          child: EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            message: 'supplier_offer_detail_error'.tr,
            subtitle: controller.error,
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: controller.load,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('Retry'.tr),
          ),
        ),
      ],
    );
  }

  Widget _emptyList() => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      SizedBox(
        height: 300.h,
        child: EmptyStateWidget(
          icon: Icons.inventory_2_outlined,
          message: 'supplier_offer_detail_empty'.tr,
        ),
      ),
    ],
  );

  Widget _offerDetails(SupplierOfferModel offer) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        _OfferPriceCard(offer: offer),
        UIHelper.verticalSpace(14.h),
        _OfferDetailSection(
          title: 'supplier_offer_product_details'.tr,
          icon: Icons.inventory_2_outlined,
          rows: [
            _OfferDetailRow('supplier_offer_bpc'.tr, offer.bpc),
            _OfferDetailRow('supplier_offer_variant'.tr, offer.variantLabel),
            _OfferDetailRow('supplier_offer_sku'.tr, offer.variantSku),
            _OfferDetailRow('supplier_offer_reference'.tr, offer.reference),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        _OfferDetailSection(
          title: 'supplier_offer_supply_details'.tr,
          icon: Icons.local_shipping_outlined,
          rows: [
            _OfferDetailRow(
              'supplier_offer_supply_mode'.tr,
              offer.supplyModeLabel,
            ),
            _OfferDetailRow(
              'supplier_offer_available_quantity'.tr,
              offer.availableQuantity.toString(),
            ),
            _OfferDetailRow(
              'supplier_offer_fulfilment_capacity'.tr,
              offer.fulfilmentCapacity.toString(),
            ),
            _OfferDetailRow(
              'supplier_offer_lead_time'.tr,
              'supplier_offer_days'.trParams({
                'count': offer.leadTimeDays.toString(),
              }),
            ),
          ],
        ),
        UIHelper.verticalSpace(12.h),
        _OfferDetailSection(
          title: 'supplier_offer_listing_details'.tr,
          icon: Icons.info_outline_rounded,
          rows: [
            _OfferDetailRow('supplier_offer_origin'.tr, offer.originLabel),
            _OfferDetailRow(
              'supplier_offer_last_updated'.tr,
              _formatDate(offer.updatedAt),
            ),
          ],
        ),
        if (offer.rateHistory.isNotEmpty) ...[
          UIHelper.verticalSpace(12.h),
          _OfferRateHistory(offer: offer),
        ],
      ],
    );
  }
}

class _OfferPriceCard extends StatelessWidget {
  final SupplierOfferModel offer;

  const _OfferPriceCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final statusColor = _offerStatusColor(context, offer.status);
    final image = offer.image;
    return Container(
      padding: EdgeInsets.all(17.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.heroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.15),
            blurRadius: 14.r,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: image.isEmpty
                    ? _offerImagePlaceholder()
                    : Image.network(
                        image,
                        width: 66.w,
                        height: 66.w,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _offerImagePlaceholder(),
                      ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (offer.variantLabel.isNotEmpty) ...[
                      UIHelper.verticalSpace(5.h),
                      Text(
                        offer.variantLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.white.withValues(alpha: 0.8),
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
          UIHelper.verticalSpace(18.h),
          Text(
            'supplier_offer_supplier_rate'.tr,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          UIHelper.verticalSpace(3.h),
          Text(
            offer.supplierRate?.display ?? '—',
            style: TextStyle(
              fontSize: 27.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          if (offer.isPreferred) ...[
            UIHelper.verticalSpace(10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 13.sp, color: Colors.white),
                  UIHelper.horizontalSpace(4.w),
                  Text(
                    'supplier_my_products_preferred'.tr,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _offerImagePlaceholder() => Container(
    width: 66.w,
    height: 66.w,
    color: Colors.white.withValues(alpha: 0.15),
    child: Icon(
      Icons.inventory_2_outlined,
      size: 28.sp,
      color: Colors.white,
    ),
  );
}

class _OfferDetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_OfferDetailRow> rows;

  const _OfferDetailSection({
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.where((row) => row.value.isNotEmpty).toList();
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
          for (var index = 0; index < visibleRows.length; index++) ...[
            _OfferInfoRow(row: visibleRows[index]),
            if (index < visibleRows.length - 1) UIHelper.verticalSpace(10.h),
          ],
        ],
      ),
    );
  }
}

class _OfferDetailRow {
  final String label;
  final String value;

  const _OfferDetailRow(this.label, this.value);
}

class _OfferInfoRow extends StatelessWidget {
  final _OfferDetailRow row;

  const _OfferInfoRow({required this.row});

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
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfferRateHistory extends StatelessWidget {
  final SupplierOfferModel offer;

  const _OfferRateHistory({required this.offer});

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
              Icon(Icons.show_chart_rounded, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Text(
                'supplier_offer_rate_history'.tr,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          for (var index = 0; index < offer.rateHistory.length; index++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDate(offer.rateHistory[index].effectiveAt),
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
                Text(
                  offer.rateHistory[index].rate,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ],
            ),
            if (index < offer.rateHistory.length - 1)
              UIHelper.verticalSpace(10.h),
          ],
        ],
      ),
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
        color: Colors.white,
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

class _OfferDetailShimmer extends StatelessWidget {
  const _OfferDetailShimmer();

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

String _formatDate(String value) {
  if (value.isEmpty) return '';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  return DateFormat('d MMM yyyy, h:mm a').format(date.toLocal());
}
