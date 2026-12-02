import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../constants/color.dart';
import '../../../helpers/ui_helpers.dart';
import '../../../helpers/all_routes.dart';
import '../data/supplier_dashboard_api.dart';
import '../model/supplier_listing_model.dart';

class SupplierListingsScreen extends StatefulWidget {
  const SupplierListingsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SupplierListingsScreen()),
    );
  }

  @override
  State<SupplierListingsScreen> createState() => _SupplierListingsScreenState();
}

class _SupplierListingsScreenState extends State<SupplierListingsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<SupplierListingModel> _listings = const [];
  bool _isLoading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch({bool showLoader = true}) async {
    if (showLoader) setState(() => _isLoading = true);
    try {
      final listings = await SupplierDashboardApi.instance.fetchListings();
      if (mounted) setState(() => _listings = listings);
    } catch (_) {
      if (mounted) setState(() => _listings = const []);
    } finally {
      if (mounted && showLoader) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _listings
        .where((listing) => listing.matches(_query))
        .toList(growable: false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_listings_title'.tr,
              subtitle: 'supplier_listings_subtitle'.tr,
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: HeroSearchField(
                controller: _searchController,
                hintText: 'Search listings...'.tr,
                onChanged: (value) => setState(() => _query = value),
                onCleared: () => setState(() => _query = ''),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _fetch(showLoader: false),
                child: _isLoading
                    ? const _ListingsShimmer()
                    : filtered.isEmpty
                    ? LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: constraints.maxHeight,
                                child: EmptyStateWidget(
                                  icon: Icons.assignment_outlined,
                                  message: _query.isEmpty
                                      ? 'No listing requests yet'.tr
                                      : 'No matching listings'.tr,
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
                            _ListingCard(listing: filtered[index]),
                      ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openNewListing,
          tooltip: 'supplier_listings_new'.tr,
          shape: const CircleBorder(),
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 4,
          child: Semantics(
            label: 'supplier_listings_new'.tr,
            button: true,
            child: const Icon(Icons.add_rounded, size: 26),
          ),
        ),
      ),
    );
  }

  void _openNewListing() {
    Navigator.pushNamed(context, Routes.newSupplierListingScreen).then((value) {
      if (value == true && mounted) _fetch(showLoader: false);
    });
  }
}

class _ListingCard extends StatelessWidget {
  final SupplierListingModel listing;

  const _ListingCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(
      context,
      listing.status,
      listing.statusLabel,
    );

    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.supplierListingDetailScreen,
          arguments: listing,
        );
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
            width: 1.w,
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
                          listing.productName,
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
                          listing.statusLabel,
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
                      _ListingMeta(
                        icon: Icons.tag_rounded,
                        label: listing.reference.isEmpty
                            ? '—'
                            : listing.reference,
                      ),
                      _ListingMeta(
                        icon: Icons.schedule_rounded,
                        label: _formatUpdated(listing.updatedAt),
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

  Color _statusColor(BuildContext context, String status, String label) {
    final key = '${status}_$label'.toLowerCase();
    if (key.contains('approved') || key.contains('active')) {
      return successGreen;
    }
    if (key.contains('reject') || key.contains('suspend')) {
      return errorRed;
    }
    if (key.contains('draft')) {
      return AppColorsTheme.textMutedColor(context);
    }
    return warningYellow;
  }

  String _formatUpdated(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return raw.isEmpty ? '—' : raw;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _ListingMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ListingMeta({required this.icon, required this.label});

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

class _ListingsShimmer extends StatelessWidget {
  const _ListingsShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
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
