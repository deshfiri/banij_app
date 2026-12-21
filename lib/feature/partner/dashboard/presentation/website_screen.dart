import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/circular_add_button.dart';
import '../../../../common_widget/hero_page_header.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/error_message.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../model/website_model.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import 'widgets/website/website_card.dart';

class WebsiteScreen extends StatefulWidget {
  final String title;

  const WebsiteScreen({
    super.key,
    this.title = 'Partner websites',
  });

  static Future<void> open(BuildContext context, {String title = 'Partner websites'}) {
    return Navigator.push(context, MaterialPageRoute(builder: (_) => WebsiteScreen(title: title)));
  }

  @override
  State<WebsiteScreen> createState() => _WebsiteScreenState();
}

class _WebsiteScreenState extends State<WebsiteScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  static const String _everyStatus = 'Every status';
  static const List<String> _statusFilters = [_everyStatus, 'Active', 'Setup pending'];

  String _selectedStatusFilter = _everyStatus;
  bool _isLoading = true;
  MyWebsitesResponseModel? _responseModel;
  final GlobalKey<RefreshIndicatorState> _refreshKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _fetchWebsites();
  }

  /// `GET /websites`. The shimmer shows only on the first load; later
  /// reloads (after a new website is requested, back from Manage, pull to
  /// refresh) keep the list on screen and swap in the answer. A failed
  /// reload keeps what is shown.
  Future<void> _fetchWebsites() async {
    final firstLoad = _responseModel == null;
    if (firstLoad && !_isLoading) setState(() => _isLoading = true);
    try {
      final response = await websiteRxObj.fetchWebsites();
      if (mounted) setState(() => _responseModel = response);
    } catch (e) {
      if (!mounted) return;
      if (firstLoad) setState(() => _responseModel = MyWebsitesResponseModel(data: [], allocations: []));
      final message = e.apiErrorMessage;
      ToastUtil.showErrorMessage(message.isEmpty ? 'Could not load your websites.' : message);
    } finally {
      if (mounted && _isLoading) setState(() => _isLoading = false);
    }
  }

  /// "New website": the request screen answers `true` once the website was
  /// requested (`POST /websites`); the list then reloads (`GET /websites`)
  /// with the refresh spinner showing, so the new website appears.
  Future<void> _openAddWebsite() async {
    final created = await Navigator.pushNamed(context, Routes.addWebsiteScreen);
    if (created != true || !mounted) return;
    final indicator = _refreshKey.currentState;
    if (indicator != null) {
      await indicator.show();
    } else {
      await _fetchWebsites();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildHeroHeader(BuildContext context) {
    return HeroPageHeader(
      title: widget.title.tr,
      subtitle: 'Every dedicated storefront on the platform.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final combinedList = WebsiteListItem.fromResponse(_responseModel);
    final filteredList =
        combinedList.where((item) => item.matches(_searchQuery, _selectedStatusFilter, _everyStatus)).toList();

    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      floatingActionButton: CircularAddButton(tooltip: 'new_website'.tr, onPressed: _openAddWebsite),
      body: Column(
        children: [
          _buildHeroHeader(context),
          UIHelper.verticalSpace(14.h),
          _WebsiteSearchBar(
            controller: _searchController,
            statusFilter: _selectedStatusFilter,
            statusFilters: _statusFilters,
            onSearchChanged: (val) => setState(() => _searchQuery = val),
            onStatusChanged: (val) => setState(() => _selectedStatusFilter = val),
          ),
          UIHelper.verticalSpace(14.h),
          Expanded(
            child: _isLoading
                ? ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                    itemCount: 4,
                    itemBuilder: (_, _) => const WebsiteCardShimmer(),
                  )
                : RefreshIndicator(
                    key: _refreshKey,
                    color: primaryOrange,
                    onRefresh: _fetchWebsites,
                    child: filteredList.isEmpty
                        // Empty states in a scrollable so pull to refresh works.
                        ? LayoutBuilder(
                            builder: (context, constraints) => SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: constraints.maxHeight,
                                child: combinedList.isEmpty ? const _NoWebsites() : const _NoMatchingWebsites(),
                              ),
                            ),
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, CircularAddButton.scrollClearance),
                            itemCount: filteredList.length,
                            // Back from Manage: reload quietly (payments,
                            // renewals and syncing change the website).
                            itemBuilder: (_, index) => WebsiteCard(
                              item: filteredList[index],
                              onReturn: _fetchWebsites,
                              accentColor: AccentStripCard.accentAt(index),
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Search field plus the status filter dropdown.
class _WebsiteSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String statusFilter;
  final List<String> statusFilters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onStatusChanged;

  const _WebsiteSearchBar({
    required this.controller,
    required this.statusFilter,
    required this.statusFilters,
    required this.onSearchChanged,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final boxDecoration = BoxDecoration(
      color: AppColorsTheme.cardBg(context),
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: AppColorsTheme.borderColor(context)),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: boxDecoration,
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: primaryOrange, size: 18.sp),
                  UIHelper.horizontalSpace(8.w),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onSearchChanged,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by name or address...',
                        hintStyle: TextStyle(
                          fontSize: 12.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
            decoration: boxDecoration,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: statusFilter,
                icon: Icon(Icons.arrow_drop_down_rounded, color: AppColorsTheme.textMainColor(context)),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColorsTheme.textMainColor(context),
                ),
                items: [
                  for (final val in statusFilters) DropdownMenuItem<String>(value: val, child: Text(val)),
                ],
                onChanged: (newVal) {
                  if (newVal != null) onStatusChanged(newVal);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoWebsites extends StatelessWidget {
  const _NoWebsites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.language_rounded,
            size: 52.sp,
            color: AppColorsTheme.textMutedColor(context),
          ),
          UIHelper.verticalSpace(12.h),
          Text(
            'website is not found',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoMatchingWebsites extends StatelessWidget {
  const _NoMatchingWebsites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No matching websites found',
        style: TextStyle(
          fontSize: 13.5.sp,
          color: AppColorsTheme.textMutedColor(context),
        ),
      ),
    );
  }
}
