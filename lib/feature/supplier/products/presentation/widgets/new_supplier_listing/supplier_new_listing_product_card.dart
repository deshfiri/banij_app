import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import 'supplier_new_listing_card.dart';
import 'supplier_new_listing_field.dart';

/// The Product card of the new listing form: name, description, category
/// and brand pickers (each with a suggestion field) and the reviewer note.
/// [categories] and [brands] are (value, label) options.
class SupplierNewListingProductCard extends StatelessWidget {
  final TextEditingController productName;
  final TextEditingController description;
  final TextEditingController categorySuggestion;
  final TextEditingController brandSuggestion;
  final TextEditingController reviewNote;
  final String? category;
  final String? brand;
  final List<(String, String)> categories;
  final List<(String, String)> brands;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onBrandChanged;

  const SupplierNewListingProductCard({
    super.key,
    required this.productName,
    required this.description,
    required this.categorySuggestion,
    required this.brandSuggestion,
    required this.reviewNote,
    required this.category,
    required this.brand,
    required this.categories,
    required this.brands,
    required this.onCategoryChanged,
    required this.onBrandChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SupplierNewListingCard(
      title: 'supplier_listing_product'.tr,
      children: [
        SupplierNewListingField(
          label: '${'supplier_listing_product_name'.tr} *',
          controller: productName,
          hint: 'e.g. Organic green tea'.tr,
        ),
        SupplierNewListingField(
          label: 'supplier_listing_description'.tr,
          controller: description,
          hint: 'Describe the product'.tr,
          maxLines: 4,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _DropdownField(
                label: 'supplier_listing_category'.tr,
                value: category,
                options: categories,
                onChanged: onCategoryChanged,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_category_suggestion'.tr,
                controller: categorySuggestion,
                hint: 'Optional',
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(14.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _DropdownField(
                label: 'supplier_listing_brand'.tr,
                value: brand,
                options: brands,
                onChanged: onBrandChanged,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierNewListingField(
                label: 'supplier_listing_brand_suggestion'.tr,
                controller: brandSuggestion,
                hint: 'Optional',
              ),
            ),
          ],
        ),
        SupplierNewListingField(
          label: 'supplier_listing_note'.tr,
          controller: reviewNote,
          hint: 'Add a note for the reviewer'.tr,
          maxLines: 3,
        ),
      ],
    );
  }
}

/// A labelled picker with None first, then [options] (shown by label, or
/// by value when the label is empty). A [value] not among them shows None.
class _DropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<(String, String)> options;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dropdownItems = <DropdownMenuItem<String>>[
      const DropdownMenuItem<String>(value: '', child: Text('None')),
      for (final option in options)
        DropdownMenuItem<String>(
          value: option.$1,
          child: Text(
            option.$2.isEmpty ? option.$1 : option.$2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
    final safeValue =
        dropdownItems
            .map((item) => item.value)
            .where((itemValue) => itemValue == (value ?? ''))
            .isNotEmpty
        ? (value ?? '')
        : '';

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          DropdownButtonFormField<String>(
            initialValue: safeValue,
            items: dropdownItems,
            onChanged: onChanged,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primaryOrange,
              size: 18.sp,
            ),
            style: TextStyle(
              fontSize: 12.5.sp,
              color: AppColorsTheme.textMainColor(context),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColorsTheme.background(context),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 13.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: AppColorsTheme.borderColor(context),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: primaryOrange, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
