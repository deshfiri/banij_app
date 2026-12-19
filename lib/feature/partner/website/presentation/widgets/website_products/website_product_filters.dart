import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/partner_website_models.dart';

/// Search field and status chips (from the API's `statuses`) above a
/// website's products, in one card.
class WebsiteProductFilters extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  /// The statuses the API offers; Selected / Published / Unpublished while
  /// it names none.
  final List<FilterOption> statuses;

  /// The chosen status; null for "All".
  final String? status;
  final ValueChanged<String?> onStatusSelected;

  const WebsiteProductFilters({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.statuses,
    required this.status,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = statuses.isNotEmpty
        ? statuses
        : const [
            FilterOption('selected', 'Selected'),
            FilterOption('published', 'Published'),
            FilterOption('unpublished', 'Unpublished'),
          ];

    Widget chip(String label, String? value) {
      final selected = status == value;
      return Padding(
        padding: EdgeInsets.only(right: 8.w),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          selectedColor: primaryOrange,
          backgroundColor: AppColorsTheme.cardBg(context),
          side: BorderSide(
            color: selected
                ? primaryOrange
                : AppColorsTheme.borderColor(context),
          ),
          labelStyle: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : AppColorsTheme.textMainColor(context),
          ),
          onSelected: (_) => onStatusSelected(value),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 1200
            ? 1200.0
            : constraints.maxWidth;
        return Center(
          child: SizedBox(
            width: width,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColorsTheme.cardBg(context),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColorsTheme.borderColor(context),
                  ),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search by product name or SKU'.tr,
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: AppColorsTheme.innerCardBg(context),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(color: primaryOrange),
                        ),
                      ),
                    ),
                    UIHelper.verticalSpace(8.h),
                    SizedBox(
                      height: 36.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          chip('All'.tr, null),
                          for (final s in options) chip(s.label.tr, s.value),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
