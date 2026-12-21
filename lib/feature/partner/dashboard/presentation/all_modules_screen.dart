import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/tab_hero_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/home_navigation.dart';
import '../../../../helpers/ui_helpers.dart';
import 'widgets/all_modules/module_config.dart';
import 'widgets/all_modules/module_filter_chips.dart';
import 'widgets/all_modules/module_section.dart';

/// "See All": every module, searchable and filterable by category, each
/// category in its own strip card under a section header.
/// Compact hero header matching the Products Screen size.
class AllModulesScreen extends StatefulWidget {
  const AllModulesScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(context, MaterialPageRoute(builder: (_) => const AllModulesScreen()));
  }

  @override
  State<AllModulesScreen> createState() => _AllModulesScreenState();
}

class _AllModulesScreenState extends State<AllModulesScreen> {
  final TextEditingController _searchController = TextEditingController();
  ModuleCategory? _category;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AppModule> get _visibleModules {
    final query = _query.trim().toLowerCase();
    return ModuleConfig.modules.where((m) {
      final matchesCategory = _category == null || m.category == _category;
      final matchesQuery = query.isEmpty || m.titleKey.tr.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final modules = _visibleModules;
    // Every match sits in its category's card, so a filter or search keeps
    // the same look as "All"; groups with no match are left out.
    final sections = [
      for (final category in ModuleCategory.values)
        (category: category, modules: modules.where((m) => m.category == category).toList()),
    ].where((s) => s.modules.isNotEmpty).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            TabHeroHeader(
              title: 'All Modules & Features'.tr,
              subtitle: 'Everything you need to run your business in one place.'.tr,
              icon: Icons.layers_outlined,
              trailing: HeroCountPill(
                label: '@count modules'.trParams({'count': '${ModuleConfig.modules.length}'}),
              ),
              onBack: () => Navigator.maybePop(context),
              onProfile: () => HomeNavigation.goToAccountTab(context),
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: HeroSearchField(
                controller: _searchController,
                hintText: 'Search modules'.tr,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            UIHelper.verticalSpace(12.h),
            ModuleFilterChips(
              selected: _category,
              onChanged: (category) => setState(() => _category = category),
            ),
            UIHelper.verticalSpace(6.h),
            Expanded(
              child: sections.isEmpty
                  ? EmptyStateWidget(icon: Icons.search_off_rounded, message: 'No modules found'.tr)
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, MediaQuery.paddingOf(context).bottom + 24.h),
                      itemCount: sections.length,
                      separatorBuilder: (_, _) => UIHelper.verticalSpace(22.h),
                      itemBuilder: (_, index) =>
                          ModuleSection(category: sections[index].category, modules: sections[index].modules),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
