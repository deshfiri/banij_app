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
import 'controllers/website_categories_controller.dart';
import 'widgets/partner_ui.dart';

/// A website's categories (step 5): add, rename, show/hide, remove, and
/// drag to arrange (the whole order is saved in one write).
class WebsiteCategoriesScreen extends StatelessWidget {
  final String websiteId;
  final String websiteName;

  /// The API to use (the app's by default).
  final PartnerWebsiteApi? api;

  const WebsiteCategoriesScreen({super.key, required this.websiteId, required this.websiteName, this.api});

  static Future<void> open(BuildContext context, {required String websiteId, required String websiteName, PartnerWebsiteApi? api}) =>
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WebsiteCategoriesScreen(websiteId: websiteId, websiteName: websiteName, api: api)),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WebsiteCategoriesController(websiteId, api: api)..load(),
      child: _CategoriesView(websiteName: websiteName),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  final String websiteName;

  const _CategoriesView({required this.websiteName});

  Future<String?> _askName(BuildContext context, {String initial = '', required String title}) {
    final input = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Text(title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: input,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: 'Category name, e.g. Sarees'.tr),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text('Cancel'.tr)),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, input.text),
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
            child: Text('Save'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ).whenComplete(input.dispose);
  }

  Future<void> _report(Future<String?> result, {String? success}) async {
    final error = await result;
    if (error != null) {
      ToastUtil.showErrorMessage(error);
    } else if (success != null) {
      ToastUtil.showSuccessMessage(success);
    }
  }

  Future<void> _add(BuildContext context, WebsiteCategoriesController c) async {
    final name = await _askName(context, title: 'New category'.tr);
    if (name == null || name.trim().isEmpty) return;
    await _report(c.add(name), success: 'Category added.'.tr);
  }

  Future<void> _rename(BuildContext context, WebsiteCategoriesController c, WebsiteCategory category) async {
    final name = await _askName(context, initial: category.name, title: 'Rename category'.tr);
    if (name == null || name.trim().isEmpty || name.trim() == category.name) return;
    await _report(c.rename(category, name));
  }

  Future<void> _remove(BuildContext context, WebsiteCategoriesController c, WebsiteCategory category) async {
    final ok = await PartnerUi.confirm(
      context,
      title: 'Remove category?'.tr,
      message: '${category.name}\n${'Its products stay on your website; they only lose this category.'.tr}',
      confirmLabel: 'Remove'.tr,
      destructive: true,
    );
    if (ok) await _report(c.remove(category), success: 'Category removed.'.tr);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteCategoriesController>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: c.isSaving ? null : () => _add(context, c),
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: Text('Add category'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Categories'.tr,
              subtitle: '$websiteName · ${'Drag to arrange'.tr}',
              trailing: c.isSaving
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                    )
                  : null,
            ),
            Expanded(child: _list(context, c)),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, WebsiteCategoriesController c) {
    if (c.isLoading && c.categories.isEmpty) return const Center(child: CircularProgressIndicator(color: primaryOrange));
    if (c.error != null && c.categories.isEmpty) return PartnerErrorView(message: c.error!, onRetry: c.load);
    if (c.categories.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.category_outlined,
        message: 'No categories yet'.tr,
        subtitle: 'Categories group your products on the storefront. They are optional.'.tr,
      );
    }
    return ReorderableListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
      buildDefaultDragHandles: false,
      itemCount: c.categories.length,
      onReorderItem: (from, to) => _report(c.move(from, to)),
      itemBuilder: (_, index) {
        final category = c.categories[index];
        return Container(
          key: ValueKey(category.id),
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
          decoration: DashboardCardDecoration.of(context, radius: 14),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Icon(Icons.drag_indicator_rounded, color: AppColorsTheme.textMutedColor(context)),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w800,
                        color: category.isActive ? AppColorsTheme.textMainColor(context) : AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      '${category.productsCount} ${'products'.tr}${category.isActive ? '' : ' · ${'Hidden'.tr}'}',
                      style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
                    ),
                  ],
                ),
              ),
              if (c.isBusy(category.id))
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: SizedBox.square(dimension: 18.sp, child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange)),
                )
              else ...[
                Tooltip(
                  message: (category.isActive ? 'Shown on the storefront' : 'Hidden from the storefront').tr,
                  child: Switch.adaptive(
                    value: category.isActive,
                    activeTrackColor: primaryOrange,
                    onChanged: (v) => _report(c.setActive(category, v)),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: AppColorsTheme.textMutedColor(context)),
                  onSelected: (action) => action == 'rename' ? _rename(context, c, category) : _remove(context, c, category),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'rename', child: Text('Rename'.tr)),
                    PopupMenuItem(value: 'remove', child: Text('Remove'.tr, style: const TextStyle(color: errorRed))),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
