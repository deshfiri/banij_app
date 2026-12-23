import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/pill_chip.dart';
import '../../model/content_product_model.dart';
import 'content_library_ui.dart';

/// A sideways row of content types: All content, then each kind.
class ContentTypeBar extends StatelessWidget {
  /// Null for all content.
  final ContentType? selected;
  final ValueChanged<ContentType?> onSelected;

  const ContentTypeBar({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PillChipBar(
      chips: [
        PillChip(
          label: 'All content'.tr,
          icon: Icons.perm_media_outlined,
          isSelected: selected == null,
          onTap: () => onSelected(null),
        ),
        for (final type in ContentType.values)
          PillChip(
            label: type.label.tr,
            icon: ContentLibraryUi.icon(type),
            isSelected: selected == type,
            onTap: () => onSelected(type),
          ),
      ],
    );
  }
}
