import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../helpers/ui_helpers.dart';
import 'supplier_batch_form_dropdown.dart';
import 'supplier_batch_form_field.dart';
import 'supplier_batch_form_section.dart';

/// The Product card of the batch product form: name, description, category
/// and brand (picked from [categories] / [brands] or suggested) and a note.
class SupplierBatchProductSection extends StatelessWidget {
  final TextEditingController productName;
  final TextEditingController description;
  final TextEditingController categorySuggestion;
  final TextEditingController brandSuggestion;
  final TextEditingController supplierNote;
  final String? categoryId;
  final String? brandId;
  final List<(String, String)> categories;
  final List<(String, String)> brands;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onBrandChanged;

  const SupplierBatchProductSection({
    super.key,
    required this.productName,
    required this.description,
    required this.categorySuggestion,
    required this.brandSuggestion,
    required this.supplierNote,
    required this.categoryId,
    required this.brandId,
    required this.categories,
    required this.brands,
    required this.onCategoryChanged,
    required this.onBrandChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SupplierBatchFormSection(
      title: 'supplier_listing_product'.tr,
      icon: Icons.inventory_2_outlined,
      children: [
        SupplierBatchFormField(
          label: 'supplier_listing_product_name'.tr,
          controller: productName,
          requiredField: true,
        ),
        SupplierBatchFormField(
          label: 'supplier_listing_description'.tr,
          controller: description,
          maxLines: 3,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormDropdown(
                label: 'supplier_listing_category'.tr,
                value: categoryId,
                options: categories,
                onChanged: onCategoryChanged,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_category_suggestion'.tr,
                controller: categorySuggestion,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormDropdown(
                label: 'supplier_listing_brand'.tr,
                value: brandId,
                options: brands,
                onChanged: onBrandChanged,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_brand_suggestion'.tr,
                controller: brandSuggestion,
              ),
            ),
          ],
        ),
        SupplierBatchFormField(
          label: 'supplier_listing_note'.tr,
          controller: supplierNote,
          maxLines: 2,
        ),
      ],
    );
  }
}
