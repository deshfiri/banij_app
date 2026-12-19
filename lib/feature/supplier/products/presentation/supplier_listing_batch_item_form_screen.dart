import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/dashboard_provider.dart';
import '../model/supplier_listing_batch_model.dart';
import 'controllers/supplier_batch_item_form_controller.dart';
import 'widgets/supplier_batch_item_form/supplier_batch_add_variant_button.dart';
import 'widgets/supplier_batch_item_form/supplier_batch_item_save_bar.dart';
import 'widgets/supplier_batch_item_form/supplier_batch_product_section.dart';
import 'widgets/supplier_batch_item_form/supplier_batch_variant_section.dart';

class SupplierListingBatchItemFormArgs {
  final String lotId;
  final SupplierListingBatchItem? item;

  const SupplierListingBatchItemFormArgs({required this.lotId, this.item});
}

/// Adds a product to batch [lotId], or edits [item] in it: the product
/// fields, its variants and the save, which closes with true. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one.
class SupplierListingBatchItemFormScreen extends StatelessWidget {
  final String lotId;
  final SupplierListingBatchItem? item;
  final SupplierBatchItemFormController? controller;

  const SupplierListingBatchItemFormScreen({
    super.key,
    required this.lotId,
    this.item,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _ItemFormView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierBatchItemFormController(lotId: lotId, item: item),
      child: const _ItemFormView(),
    );
  }
}

/// The page: the header, the form and the save bar.
class _ItemFormView extends StatelessWidget {
  const _ItemFormView();

  @override
  Widget build(BuildContext context) {
    final isEditing = context.select<SupplierBatchItemFormController, bool>(
      (c) => c.isEditing,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: isEditing
                  ? 'supplier_batch_item_edit_title'.tr
                  : 'supplier_batch_item_add_title'.tr,
              subtitle: 'supplier_batch_item_form_subtitle'.tr,
            ),
            const Expanded(child: _ItemFormBody()),
          ],
        ),
        bottomNavigationBar: const _ItemFormSaveBar(),
      ),
    );
  }
}

/// The product card, a card per variant and Add variation.
class _ItemFormBody extends StatelessWidget {
  const _ItemFormBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierBatchItemFormController>();
    final variants = controller.variants;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ItemFormProduct(),
            UIHelper.verticalSpace(14.h),
            for (var index = 0; index < variants.length; index++) ...[
              SupplierBatchVariantSection(
                index: index,
                variant: variants[index],
                canRemove: variants.length > 1,
                onRemove: () => controller.removeVariant(index),
                onSupplyModeChanged: (value) =>
                    controller.setSupplyMode(index, value),
                onPickExpectedAvailability: () =>
                    _ItemFormActions.pickExpectedAvailability(context, index),
                onShipsByBoxChanged: (value) =>
                    controller.setShipsByBox(index, value),
                onFragileChanged: (value) =>
                    controller.setFragile(index, value),
              ),
              UIHelper.verticalSpace(14.h),
            ],
            SupplierBatchAddVariantButton(onPressed: controller.addVariant),
          ],
        ),
      ),
    );
  }
}

/// The product card, its category and brand pickers fed by the catalog and
/// product options the dashboard loaded.
class _ItemFormProduct extends StatelessWidget {
  const _ItemFormProduct();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierBatchItemFormController>();
    final provider = context.watch<DashboardProvider>();
    final catalogOptions = provider.catalogResponseModel?.options;
    final productOptions = provider.myProductResponse?.options;

    return SupplierBatchProductSection(
      productName: controller.productName,
      description: controller.description,
      categorySuggestion: controller.categorySuggestion,
      brandSuggestion: controller.brandSuggestion,
      supplierNote: controller.supplierNote,
      categoryId: controller.categoryId,
      brandId: controller.brandId,
      categories: _mergeOptions([
        for (final option in catalogOptions?.categories ?? const [])
          (option.value ?? '', option.label ?? ''),
        for (final option in productOptions?.categories ?? const [])
          (option.value ?? '', option.label ?? ''),
      ]),
      brands: _mergeOptions([
        for (final option in catalogOptions?.brands ?? const [])
          (option.value ?? '', option.label ?? ''),
        for (final option in productOptions?.brands ?? const [])
          (option.value ?? '', option.label ?? ''),
      ]),
      onCategoryChanged: controller.setCategory,
      onBrandChanged: controller.setBrand,
    );
  }

  /// The (id, label) pairs with an id, the first label kept for each id.
  static List<(String, String)> _mergeOptions(
    Iterable<(String, String)> values,
  ) {
    final options = <String, String>{};
    for (final (id, label) in values) {
      if (id.isNotEmpty) options.putIfAbsent(id, () => label);
    }
    return [for (final entry in options.entries) (entry.key, entry.value)];
  }
}

/// Add product, or Save changes; disabled while saving.
class _ItemFormSaveBar extends StatelessWidget {
  const _ItemFormSaveBar();

  @override
  Widget build(BuildContext context) {
    final isEditing = context.select<SupplierBatchItemFormController, bool>(
      (c) => c.isEditing,
    );
    final isSaving = context.select<SupplierBatchItemFormController, bool>(
      (c) => c.isSaving,
    );
    return SupplierBatchItemSaveBar(
      isEditing: isEditing,
      isSaving: isSaving,
      onSave: () => _ItemFormActions.save(context),
    );
  }
}

/// What the form's buttons do that needs the screen: the date and time
/// pickers, and the save with its toasts and closing.
abstract final class _ItemFormActions {
  /// Checks the form (saying what is wrong), sends it through the
  /// controller, says how it went and, once saved, closes with true.
  static Future<void> save(BuildContext context) async {
    final controller = context.read<SupplierBatchItemFormController>();
    if (controller.isSaving) return;
    final validationError = controller.validate();
    if (validationError != null) {
      ToastUtil.showErrorMessage(validationError);
      return;
    }

    try {
      await controller.submit();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage(
        controller.isEditing
            ? 'supplier_batch_item_updated'.tr
            : 'supplier_batch_item_added'.tr,
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Asks for the date, then the time, variant [index] is expected to be
  /// available and writes it, in UTC, into its field.
  static Future<void> pickExpectedAvailability(
    BuildContext context,
    int index,
  ) async {
    final controller = context
        .read<SupplierBatchItemFormController>()
        .variants[index]
        .expectedAvailabilityAt;
    final parsed = DateTime.tryParse(controller.text.trim())?.toLocal();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: parsed ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: parsed == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(parsed),
    );
    if (time == null || !context.mounted) return;
    controller.text = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    ).toUtc().toIso8601String();
  }
}
