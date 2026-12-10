import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../common_widget/hero_shell.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/home_navigation.dart';
import '../../../helpers/ui_helpers.dart';
import '../../../networks/api_access.dart';
import '../../../providers/notification_provider.dart';
import '../model/current_user_model.dart';
import 'widgets/all_modules/module_config.dart';
import 'widgets/all_modules/module_filter_chips.dart';
import 'widgets/quick_access_section_widget.dart';

/// "See All": every module, searchable and filterable by category.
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
    // Group by category only for the unfiltered "All" view.
    final grouped = _category == null && _query.trim().isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            _AllModulesHeroHeader(
              title: 'All Modules & Features'.tr,
              subtitle: 'Everything you need to run your business in one place.'.tr,
              icon: Icons.apps_rounded,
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
              child: modules.isEmpty
                  ? EmptyStateWidget(icon: Icons.search_off_rounded, message: 'No modules found'.tr)
                  : CustomScrollView(
                      slivers: [
                        if (grouped)
                          for (final category in ModuleCategory.values) ...[
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 10.h),
                              sliver: SliverToBoxAdapter(
                                child: DashboardSectionHeader(title: category.labelKey.tr),
                              ),
                            ),
                            _ModuleGrid(modules: modules.where((m) => m.category == category).toList()),
                          ]
                        else ...[
                          SliverToBoxAdapter(child: UIHelper.verticalSpace(10.h)),
                          _ModuleGrid(modules: modules),
                        ],
                        SliverToBoxAdapter(child: UIHelper.verticalSpace(24.h)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllModulesHeroHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget trailing;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  const _AllModulesHeroHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.trailing,
    required this.onBack,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);

    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder(
            stream: currentUserRxObj.getCurrentUserData,
            builder: (context, snapshot) {
              final user = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data : null;
              return HeroTopBar(
                onBack: onBack,
                unreadCount: context.select<NotificationProvider, int>((p) => p.unreadCount),
                onNotifications: () => Navigator.pushNamed(context, Routes.notificationScreen),
                avatarName: user?.name ?? '',
                onProfile: onProfile,
              );
            },
          ),
          SizedBox(height: 8 * scale),
          Row(
            children: [
              HeroIconTile(icon: icon, size: 44),
              SizedBox(width: 12 * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 18 * scale,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2 * scale),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5 * scale,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8 * scale),
              trailing,
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  final List<AppModule> modules;

  const _ModuleGrid({required this.modules});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      // Same tile, size and spacing as the dashboard's Quick Access row.
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 10.h,
          mainAxisExtent: 114.h,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final module = modules[index];
            return QuickAccessTile(
              title: module.titleKey.tr,
              iconAsset: module.iconAsset,
              onTap: module.open == null ? null : () => module.open!(context),
            );
          },
          childCount: modules.length,
        ),
      ),
    );
  }
}
