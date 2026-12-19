import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import 'supplier_operation_items.dart';

/// The Operations items in the partner Business tab's tool grid
/// ([QuickAccessGrid] of [QuickAccessTile]s, three to a row). Tiles with a
/// route open it; the others are display only. For use inside a scroll
/// view (shrink-wraps, does not scroll itself).
class SupplierOperationsMenu extends StatelessWidget {
  final List<SupplierOperationItem> items;

  const SupplierOperationsMenu({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return QuickAccessGrid(
      tiles: [
        for (final item in items)
          QuickAccessTile(
            title: item.titleKey.tr,
            icon: item.icon,
            onTap: item.routeName == null ? null : () => Navigator.pushNamed(context, item.routeName!),
          ),
      ],
    );
  }
}
