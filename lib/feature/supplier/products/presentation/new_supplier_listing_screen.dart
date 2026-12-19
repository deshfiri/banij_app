import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/error_message.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/dashboard_provider.dart';
import 'controllers/new_supplier_listing_controller.dart';
import 'widgets/new_supplier_listing/supplier_new_listing_buttons.dart';
import 'widgets/new_supplier_listing/supplier_new_listing_product_card.dart';
import 'widgets/new_supplier_listing/supplier_new_listing_variation_card.dart';

/// The new listing request form: the product, its category and brand
/// (picked from the [DashboardProvider] options) and one or more
/// variations. Saving creates the request, keeps the form as the device
/// draft and closes with true. Pass a [controller] to drive it from outside
/// (tests); otherwise it creates one and restores the draft on open.
class NewSupplierListingScreen extends StatelessWidget {
  final NewSupplierListingController? controller;

  const NewSupplierListingScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _NewListingView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => NewSupplierListingController()..restoreDraft(),
      child: const _NewListingView(),
    );
  }
}

/// The page: the header and the scrolling form below it.
class _NewListingView extends StatelessWidget {
  const _NewListingView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_listing_form_title'.tr,
              subtitle: 'supplier_listing_form_subtitle'.tr,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                  child: const _NewListingForm(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The product card, a card per variation and the buttons under them.
class _NewListingForm extends StatelessWidget {
  const _NewListingForm();

  @override
  Widget build(BuildContext context) {
    final variations = context.watch<NewSupplierListingController>().variations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _ProductSection(),
        UIHelper.verticalSpace(14.h),
        for (var index = 0; index < variations.length; index++) ...[
          SupplierNewListingVariationCard(
            number: index + 1,
            variation: variations[index],
          ),
          UIHelper.verticalSpace(14.h),
        ],
        const _FormButtons(),
      ],
    );
  }
}

/// The product fields, with the category and brand options from the
/// catalogue and the supplier's products.
class _ProductSection extends StatelessWidget {
  const _ProductSection();

  @override
  Widget build(BuildContext context) {
    final form = context.watch<NewSupplierListingController>();
    final provider = context.watch<DashboardProvider>();
    final catalogOptions = provider.catalogResponseModel?.options;
    final productOptions = provider.myProductResponse?.options;
    final categories = <(String, String)>[
      for (final option in catalogOptions?.categories ?? const [])
        (option.value ?? '', option.label ?? ''),
      for (final option in productOptions?.categories ?? const [])
        (option.value ?? '', option.label ?? ''),
    ];
    final brands = <(String, String)>[
      for (final option in catalogOptions?.brands ?? const [])
        (option.value ?? '', option.label ?? ''),
      for (final option in productOptions?.brands ?? const [])
        (option.value ?? '', option.label ?? ''),
    ];

    return SupplierNewListingProductCard(
      productName: form.productName,
      description: form.description,
      categorySuggestion: form.categorySuggestion,
      brandSuggestion: form.brandSuggestion,
      reviewNote: form.reviewNote,
      category: form.category,
      brand: form.brand,
      categories: categories,
      brands: brands,
      onCategoryChanged: form.setCategory,
      onBrandChanged: form.setBrand,
    );
  }
}

/// Add variation and Save draft; rebuilt only when saving starts or stops.
class _FormButtons extends StatelessWidget {
  const _FormButtons();

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select<NewSupplierListingController, bool>(
      (c) => c.isSaving,
    );
    return SupplierNewListingButtons(
      isSaving: isSaving,
      onAddVariation: () =>
          context.read<NewSupplierListingController>().addVariation(),
      onSave: () => _NewListingActions.save(context),
    );
  }
}

/// What Save draft does: says what is missing, or creates the request,
/// says it saved and closes with true; a refused request is shown and the
/// form stays.
abstract final class _NewListingActions {
  static Future<void> save(BuildContext context) async {
    final controller = context.read<NewSupplierListingController>();
    if (controller.isSaving) return;
    final error = controller.validationError();
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
      return;
    }
    try {
      await controller.submit();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('Listing draft saved'.tr);
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(error.apiErrorMessage);
    }
  }
}
