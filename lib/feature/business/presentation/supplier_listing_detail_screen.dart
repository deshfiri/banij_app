import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../constants/app_constants.dart';
import '../../../constants/color.dart';
import '../../../helpers/di.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_dashboard_api.dart';
import '../model/supplier_listing_model.dart';

class SupplierListingDetailScreen extends StatefulWidget {
  final SupplierListingModel listing;

  const SupplierListingDetailScreen({super.key, required this.listing});

  @override
  State<SupplierListingDetailScreen> createState() =>
      _SupplierListingDetailScreenState();
}

class _SupplierListingDetailScreenState
    extends State<SupplierListingDetailScreen> {
  late SupplierListingModel _listing;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _listing = widget.listing;
    _fetch();
  }

  Future<void> _fetch({bool showLoader = true}) async {
    if (showLoader) setState(() => _isLoading = true);
    try {
      final listing = await SupplierDashboardApi.instance.fetchListing(
        _listing.id.isNotEmpty ? _listing.id : _listing.reference,
      );
      if (!mounted) return;
      setState(() {
        _listing = listing;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  bool get _isDraft =>
      _listing.status.toLowerCase().contains('draft') ||
      _listing.status.isEmpty ||
      _listing.isEditable;

  bool get _isUnderReview => _listing.status.toLowerCase().contains('review');

  Future<void> _submit() async {
    try {
      await SupplierDashboardApi.instance.submitListing(
        _listing.id.isNotEmpty ? _listing.id : _listing.reference,
      );
      if (!mounted) return;
      ToastUtil.showSuccessMessage('Listing submitted for review');
      await _fetch(showLoader: false);
    } catch (error) {
      if (!mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> _archive() async {
    try {
      await SupplierDashboardApi.instance.archiveListing(
        _listing.id.isNotEmpty ? _listing.id : _listing.reference,
      );
      if (!mounted) return;
      ToastUtil.showSuccessMessage('Draft archived');
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(
      context,
      _listing.status,
      _listing.statusLabel,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: _listing.productName,
              subtitle: _listing.reference,
              badge: Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.40),
                  ),
                ),
                child: Text(
                  _listing.statusLabel.isEmpty ? 'Draft' : _listing.statusLabel,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _fetch(showLoader: false),
                child: _isLoading
                    ? const _ListingDetailShimmer()
                    : _isUnderReview
                    ? _UnderReviewListingBody(
                        listing: _listing,
                        statusColor: statusColor,
                      )
                    : _DraftListingBody(
                        listing: _listing,
                        onSubmit: _submit,
                        onArchive: _archive,
                        isDraft: _isDraft,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context, String status, String label) {
    final key = '${status}_$label'.toLowerCase();
    if (key.contains('review') || key.contains('submitted')) return infoBlue;
    if (key.contains('approved') || key.contains('active')) {
      return successGreen;
    }
    if (key.contains('reject') || key.contains('failed')) return errorRed;
    return AppColorsTheme.textMutedColor(context);
  }
}

class _DraftListingBody extends StatelessWidget {
  final SupplierListingModel listing;
  final VoidCallback onSubmit;
  final VoidCallback onArchive;
  final bool isDraft;

  const _DraftListingBody({
    required this.listing,
    required this.onSubmit,
    required this.onArchive,
    required this.isDraft,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: _cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Variations',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              if (listing.items.isEmpty)
                const _VariantPlaceholder()
              else
                for (final variant in listing.items)
                  _DraftVariantTile(variant: variant),
            ],
          ),
        ),
        if (isDraft) ...[
          UIHelper.verticalSpace(18.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryOrange,
                    foregroundColor: Colors.white,
                    minimumSize: Size.fromHeight(48.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: const Text(
                    'Submit for review',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: onArchive,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorsTheme.textMainColor(context),
                    minimumSize: Size.fromHeight(48.h),
                    side: BorderSide(
                      color: AppColorsTheme.borderColor(context),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: const Text(
                    'Archive draft',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _UnderReviewListingBody extends StatelessWidget {
  final SupplierListingModel listing;
  final Color statusColor;

  const _UnderReviewListingBody({
    required this.listing,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: _cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Variations',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              if (listing.items.isEmpty)
                const _VariantPlaceholder()
              else
                for (final variant in listing.items)
                  _ReviewVariantTile(
                    variant: variant,
                    statusColor: statusColor,
                  ),
            ],
          ),
        ),
        UIHelper.verticalSpace(12.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: AppColorsTheme.cardBg(context),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  'This request is being reviewed and cannot be changed.',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (listing.history.isNotEmpty) ...[
          UIHelper.verticalSpace(16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: _cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Review history',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(10.h),
                for (final history in listing.history) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          history.newStatus,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                      ),
                      Text(
                        _formatHistoryDate(history.changedAt),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ],
                  ),
                  if (history.reason.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 3.h, bottom: 8.h),
                      child: Text(
                        history.reason,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
        if (listing.primaryImageUrl != null &&
            listing.primaryImageUrl!.isNotEmpty) ...[
          UIHelper.verticalSpace(16.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: CachedNetworkImage(
              imageUrl: listing.primaryImageUrl!,
              width: double.infinity,
              height: 180.h,
              fit: BoxFit.cover,
              httpHeaders: _mediaHeaders(),
              errorWidget: (_, _, _) => Container(
                height: 180.h,
                color: AppColorsTheme.innerCardBg(context),
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DraftVariantTile extends StatelessWidget {
  final SupplierListingVariantModel variant;

  const _DraftVariantTile({required this.variant});

  @override
  Widget build(BuildContext context) {
    return _VariantTile(variant: variant, statusColor: warningYellow);
  }
}

class _ReviewVariantTile extends StatelessWidget {
  final SupplierListingVariantModel variant;
  final Color statusColor;

  const _ReviewVariantTile({required this.variant, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    return _VariantTile(variant: variant, statusColor: statusColor);
  }
}

class _VariantTile extends StatelessWidget {
  final SupplierListingVariantModel variant;
  final Color statusColor;

  const _VariantTile({required this.variant, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.background(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.label.isEmpty
                      ? (variant.supplierSku.isEmpty
                            ? 'Variation'
                            : variant.supplierSku)
                      : variant.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(4.h),
                Text(
                  'Your rate (BDT): ${variant.rate.isEmpty ? '—' : variant.rate}  •  '
                  'Available quantity: ${variant.availableQuantity}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              variant.statusLabel.isEmpty ? 'Pending' : variant.statusLabel,
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w800,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VariantPlaceholder extends StatelessWidget {
  const _VariantPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72.h,
      decoration: BoxDecoration(
        color: AppColorsTheme.background(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
    );
  }
}

class _ListingDetailShimmer extends StatelessWidget {
  const _ListingDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(20.w),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Container(
          height: 180.h,
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: AppColorsTheme.cardBg(context),
    borderRadius: BorderRadius.circular(18.r),
    border: Border.all(
      color: isDark
          ? darkCardBorderColor
          : primaryOrange.withValues(alpha: 0.20),
    ),
  );
}

Map<String, String> _mediaHeaders() {
  final token = appData.read(kKeyAccessToken)?.toString() ?? '';
  return token.isEmpty
      ? const <String, String>{}
      : <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        };
}

String _formatHistoryDate(String raw) {
  final date = DateTime.tryParse(raw);
  if (date == null) return raw;
  return '${date.month}/${date.day}/${date.year}, '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
