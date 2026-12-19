import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/segmented_pill_tabs.dart';
import 'product_list_type.dart';

/// All Products / My Products switch.
class ProductTypeTabBar extends StatelessWidget {
  final ProductListType selectedType;
  final ValueChanged<ProductListType> onSelected;

  const ProductTypeTabBar({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const types = ProductListType.values;

    return SegmentedPillTabs(
      tabs: [for (final type in types) SegmentedPillTab(label: type.labelKey.tr, icon: type.icon)],
      selectedIndex: types.indexOf(selectedType),
      onSelected: (index) => onSelected(types[index]),
    );
  }
}
