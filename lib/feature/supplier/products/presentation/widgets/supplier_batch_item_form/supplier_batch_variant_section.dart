import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/supplier_batch_item_form_controller.dart';
import 'supplier_batch_form_dropdown.dart';
import 'supplier_batch_form_field.dart';
import 'supplier_batch_form_section.dart';

/// The card of variant [index] of the batch product form: label, rate,
/// stock and supply, availability, warranty and returns, then the shipping
/// details; a remove button when [canRemove].
class SupplierBatchVariantSection extends StatelessWidget {
  final int index;
  final SupplierBatchVariantDraft variant;
  final bool canRemove;
  final VoidCallback onRemove;
  final ValueChanged<String> onSupplyModeChanged;
  final VoidCallback onPickExpectedAvailability;
  final ValueChanged<bool> onShipsByBoxChanged;
  final ValueChanged<bool> onFragileChanged;

  const SupplierBatchVariantSection({
    super.key,
    required this.index,
    required this.variant,
    required this.canRemove,
    required this.onRemove,
    required this.onSupplyModeChanged,
    required this.onPickExpectedAvailability,
    required this.onShipsByBoxChanged,
    required this.onFragileChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SupplierBatchFormSection(
      title: '${'supplier_listing_variations'.tr} ${index + 1}',
      icon: Icons.tune_rounded,
      trailing: canRemove
          ? IconButton(
              onPressed: onRemove,
              tooltip: 'supplier_batch_item_remove_variant'.tr,
              icon: const Icon(Icons.delete_outline_rounded, color: errorRed),
            )
          : null,
      children: [
        SupplierBatchFormField(
          label: 'supplier_listing_variation_label'.tr,
          controller: variant.label,
          requiredField: true,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_reference'.tr,
                controller: variant.sku,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_rate'.tr,
                controller: variant.rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                requiredField: true,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BatchFormValue(
                label: 'supplier_batch_currency'.tr,
                value: supplierBatchCurrencyCode,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormDropdown(
                label: 'supplier_batch_supply_mode'.tr,
                value: variant.supplyMode,
                options: [
                  ('ready_stock', 'supplier_batch_ready_stock'.tr),
                  ('on_demand', 'supplier_batch_on_demand'.tr),
                ],
                onChanged: (value) {
                  if (value != null) onSupplyModeChanged(value);
                },
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_quantity'.tr,
                controller: variant.available,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_minimum'.tr,
                controller: variant.minimum,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_lead_time'.tr,
                controller: variant.leadTime,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_batch_fulfilment_capacity'.tr,
                controller: variant.capacity,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        SupplierBatchFormField(
          label: 'supplier_batch_expected_availability'.tr,
          controller: variant.expectedAvailabilityAt,
          hint: '2026-12-03T08:43:10Z',
          readOnly: true,
          onTap: onPickExpectedAvailability,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_warranty'.tr,
                controller: variant.warranty,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_listing_returns'.tr,
                controller: variant.returns,
              ),
            ),
          ],
        ),
        Divider(height: 1.h, color: AppColorsTheme.borderColor(context)),
        UIHelper.verticalSpace(10.h),
        _BatchFormSectionLabel(label: 'supplier_batch_shipping_details'.tr),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_batch_net_weight'.tr,
                controller: variant.netWeight,
                keyboardType: TextInputType.number,
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_batch_shipping_weight'.tr,
                controller: variant.shippingWeight,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_batch_length'.tr,
                controller: variant.length,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_batch_width'.tr,
                controller: variant.width,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            Expanded(
              child: SupplierBatchFormField(
                label: 'supplier_batch_height'.tr,
                controller: variant.height,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
          ],
        ),
        _BatchToggle(
          title: 'supplier_batch_ships_by_box'.tr,
          value: variant.shipsByBox,
          onChanged: onShipsByBoxChanged,
        ),
        if (variant.shipsByBox) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SupplierBatchFormField(
                  label: 'supplier_batch_pieces_per_box'.tr,
                  controller: variant.piecesPerBox,
                  keyboardType: TextInputType.number,
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: SupplierBatchFormField(
                  label: 'supplier_batch_box_weight'.tr,
                  controller: variant.boxWeight,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SupplierBatchFormField(
                  label: 'supplier_batch_box_length'.tr,
                  controller: variant.boxLength,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: SupplierBatchFormField(
                  label: 'supplier_batch_box_width'.tr,
                  controller: variant.boxWidth,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: SupplierBatchFormField(
                  label: 'supplier_batch_box_height'.tr,
                  controller: variant.boxHeight,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
        ],
        _BatchToggle(
          title: 'supplier_batch_fragile'.tr,
          value: variant.isFragile,
          onChanged: onFragileChanged,
        ),
      ],
    );
  }
}

class _BatchFormValue extends StatelessWidget {
  final String label;
  final String value;

  const _BatchFormValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(5.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColorsTheme.background(context),
              borderRadius: BorderRadius.circular(11.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchFormSectionLabel extends StatelessWidget {
  final String label;

  const _BatchFormSectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w900,
          color: AppColorsTheme.textMainColor(context),
        ),
      ),
    );
  }
}

class _BatchToggle extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _BatchToggle({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: primaryOrange,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
