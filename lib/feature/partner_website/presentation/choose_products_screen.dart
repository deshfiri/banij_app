import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../data/partner_website_api.dart';
import '../model/partner_website_models.dart';
import 'controllers/choose_products_controller.dart';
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
  static Future<List<WebsiteProduct>> open(BuildContext context, {required String websiteId, PartnerWebsiteApi? api}) async {
    final added = await Navigator.push<List<WebsiteProduct>>(
      context,
      MaterialPageRoute(builder: (_) => ChooseProductsScreen(websiteId: websiteId, api: api)),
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

class _ChooseView extends StatefulWidget {
  const _ChooseView();

  @override
  State<_ChooseView> createState() => _ChooseViewState();
}

class _ChooseViewState extends State<_ChooseView> {
  final _scroll = ScrollController();
  Timer? _debounce;

  ChooseProductsController get _controller => context.read<ChooseProductsController>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) _controller.loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _close() => Navigator.pop(context, List<WebsiteProduct>.of(_controller.added));

  Future<void> _add(DropshippingProduct product) async {
    final error = await _controller.add(product);
    if (!mounted) return;
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
    } else if (_controller.stateOf(product.slug) == ChooseState.added) {
      ToastUtil.showSuccessMessage('Added. Set its price and publish it.'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChooseProductsController>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColorsTheme.background(context),
          body: Column(
            children: [
              HeroPageHeader(
                title: 'Choose products'.tr,
                subtitle: c.added.isEmpty ? 'From the dropshipping catalogue'.tr : '${c.added.length} ${'added'.tr}',
                onBack: _close,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                child: TextField(
                  onChanged: (v) {
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 400), () => _controller.setSearch(v));
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search the catalogue'.tr,
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColorsTheme.cardBg(context),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide(color: AppColorsTheme.borderColor(context))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide(color: AppColorsTheme.borderColor(context))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: const BorderSide(color: primaryOrange)),
                  ),
                ),
              ),
              Expanded(child: _list(c)),
            ],
          ),
          bottomNavigationBar: c.added.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                    child: ElevatedButton(
                      onPressed: _close,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryOrange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      ),
                      child: Text('${'Done'.tr} · ${c.added.length} ${'added'.tr}', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _list(ChooseProductsController c) {
    if (c.isLoading && c.products.isEmpty) return const Center(child: CircularProgressIndicator(color: primaryOrange));
    if (c.error != null && c.products.isEmpty) return PartnerErrorView(message: c.error!, onRetry: c.refresh);
    if (c.products.isEmpty) {
      return EmptyStateWidget(icon: Icons.search_off_rounded, message: 'No products found'.tr, subtitle: 'Try another search.'.tr);
    }
    return ListView.builder(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
      itemCount: c.products.length + (c.hasMore ? 1 : 0),
      itemBuilder: (_, index) {
        if (index >= c.products.length) {
          return Padding(padding: EdgeInsets.all(16.w), child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: primaryOrange)));
        }
        final product = c.products[index];
        return _CatalogueCard(product: product, state: c.stateOf(product.slug), onAdd: () => _add(product));
      },
    );
  }
}

class _CatalogueCard extends StatelessWidget {
  final DropshippingProduct product;
  final ChooseState state;
  final VoidCallback onAdd;

  const _CatalogueCard({required this.product, required this.state, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final range = [product.minimumPrice?.display, product.maximumPrice?.display].whereType<String>().join(' – ');
    final size = 60.w;
    final placeholder = Container(width: size, height: size, color: AppColorsTheme.innerCardBg(context), child: Icon(Icons.image_outlined, color: muted));

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: DashboardCardDecoration.of(context, radius: 16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: product.imageUrl == null
                ? placeholder
                : CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => placeholder,
                    errorWidget: (_, _, _) => placeholder,
                  ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context))),
                UIHelper.verticalSpace(2.h),
                Text(
                  [product.sku, product.category].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: muted),
                ),
                if (product.suggestedPrice != null) ...[
                  UIHelper.verticalSpace(4.h),
                  Text('${'Suggested'.tr} ${product.suggestedPrice!.display}', style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800, color: primaryOrange)),
                ],
                if (range.isNotEmpty) Text(range, style: TextStyle(fontSize: 10.5.sp, color: muted)),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          switch (state) {
            ChooseState.added => PartnerStatusChip(label: 'Added'.tr, status: 'published', icon: Icons.check_circle_outline_rounded),
            ChooseState.alreadySelected => PartnerStatusChip(label: 'On your website'.tr, status: 'active', icon: Icons.storefront_outlined),
            _ => PartnerActionButton(label: 'Add'.tr, icon: Icons.add_rounded, filled: true, busy: state == ChooseState.adding, onPressed: onAdd),
          },
        ],
      ),
    );
  }
}
