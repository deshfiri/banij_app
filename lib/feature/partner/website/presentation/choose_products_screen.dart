import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import 'controllers/choose_products_controller.dart';
import 'widgets/choose_products/catalogue_product_card.dart';
import 'widgets/partner_load_more_spinner.dart';
import 'widgets/partner_ui.dart';

/// Pick dropshipping catalogue products for a website (step 6A). Added
/// products start as "selected" (not on sale); the list screen prices and
/// publishes them. Pops with the new selections.
class ChooseProductsScreen extends StatelessWidget {
  final String websiteId;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const ChooseProductsScreen({super.key, required this.websiteId, this.api});

  /// The selections made (empty when none).
  static Future<List<WebsiteProduct>> open(
    BuildContext context, {
    required String websiteId,
    PartnerWebsiteApi? api,
  }) async {
    final added = await Navigator.push<List<WebsiteProduct>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChooseProductsScreen(websiteId: websiteId, api: api),
      ),
    );
    return added ?? const [];
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChooseProductsController(websiteId, api: api)..refresh(),
      child: const _ChooseView(),
    );
  }
}

/// The page: the header, the search box, the catalogue and, once something
/// is added, Done. Leaving any way pops with the selections.
class _ChooseView extends StatelessWidget {
  const _ChooseView();

  void _close(BuildContext context) =>
      Navigator.pop(context, List<WebsiteProduct>.of(context.read<ChooseProductsController>().added));

  Future<void> _add(BuildContext context, DropshippingProduct product) async {
    final controller = context.read<ChooseProductsController>();
    final error = await controller.add(product);
    if (!context.mounted) return;
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
    } else if (controller.stateOf(product.slug) == ChooseState.added) {
      ToastUtil.showSuccessMessage('Added. Set its price and publish it.'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChooseProductsController>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColorsTheme.pageBackground(context),
          body: Column(
            children: [
              HeroPageHeader(
                title: 'Choose products'.tr,
                subtitle: c.added.isEmpty ? 'From the dropshipping catalogue'.tr : '${c.added.length} ${'added'.tr}',
                onBack: () => _close(context),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                child: TextField(
                  onChanged: c.onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search the catalogue'.tr,
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColorsTheme.cardBg(context),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: primaryOrange),
                    ),
                  ),
                ),
              ),
              Expanded(child: _ChooseList(onAdd: (product) => _add(context, product))),
            ],
          ),
          bottomNavigationBar: c.added.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                    child: ElevatedButton(
                      onPressed: () => _close(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryOrange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      ),
                      child: Text(
                        '${'Done'.tr} · ${c.added.length} ${'added'.tr}',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The catalogue: a spinner on the first load, the error or "No products
/// found" in its place, else the cards and a spinner while more pages
/// remain. Stateful only to own the list's [ScrollController], which loads
/// the next page when the list nears its end.
class _ChooseList extends StatefulWidget {
  final ValueChanged<DropshippingProduct> onAdd;

  const _ChooseList({required this.onAdd});

  @override
  State<_ChooseList> createState() => _ChooseListState();
}

class _ChooseListState extends State<_ChooseList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        context.read<ChooseProductsController>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChooseProductsController>();
    if (c.isLoading && c.products.isEmpty) return const Center(child: CircularProgressIndicator(color: primaryOrange));
    if (c.error != null && c.products.isEmpty) return PartnerErrorView(message: c.error!, onRetry: c.refresh);
    if (c.products.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        message: 'No products found'.tr,
        subtitle: 'Try another search.'.tr,
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
      itemCount: c.products.length + (c.hasMore ? 1 : 0),
      itemBuilder: (_, index) {
        if (index >= c.products.length) return const PartnerLoadMoreSpinner();
        final product = c.products[index];
        return CatalogueProductCard(
          product: product,
          state: c.stateOf(product.slug),
          onAdd: () => widget.onAdd(product),
          accentColor: AccentStripCard.accentAt(index),
        );
      },
    );
  }
}
