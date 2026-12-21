import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../../../shared/dashboard/presentation/widgets/tile_section.dart';
import 'module_config.dart';

/// One group on the All Modules screen: a [TileSection] titled with the
/// category, its strip in the category's [ModuleCategory.accentColor], and
/// one Quick Access tile per module.
class ModuleSection extends StatelessWidget {
  final ModuleCategory category;
  final List<AppModule> modules;

  const ModuleSection({super.key, required this.category, required this.modules});

  @override
  Widget build(BuildContext context) {
    return TileSection(
      title: category.labelKey.tr,
      accentColor: category.accentColor,
      tiles: [
        for (final module in modules)
          QuickAccessTile(
            title: module.titleKey.tr,
            iconAsset: module.iconAsset,
            onTap: module.open == null ? null : () => module.open!(context),
          ),
      ],
    );
  }
}
