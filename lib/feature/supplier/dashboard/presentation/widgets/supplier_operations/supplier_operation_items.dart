import 'package:flutter/material.dart';

import '../../../../../../helpers/all_routes.dart';

/// One tile of the supplier Operations tab. The title is a translation key.
class SupplierOperationItem {
  final String titleKey;
  final IconData icon;

  /// Screen opened on tap. Null until that screen exists: the tile is then
  /// shown but not tappable.
  final String? routeName;

  const SupplierOperationItem({
    required this.titleKey,
    required this.icon,
    this.routeName,
  });

  /// In the supplier portal's order.
  static const List<SupplierOperationItem> all = [
    SupplierOperationItem(
      titleKey: 'supplier_op_listings',
      icon: Icons.assignment_outlined,
      routeName: Routes.supplierListingsScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_batches',
      icon: Icons.layers_outlined,
      routeName: Routes.supplierListingBatchesScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_products',
      icon: Icons.view_in_ar_outlined,
      routeName: Routes.supplierMyProductsScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_stock',
      icon: Icons.inventory_2_outlined,
      routeName: Routes.supplierStockScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_allocations',
      icon: Icons.content_paste_search_outlined,
      routeName: Routes.supplierAllocationsScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_fulfilment',
      icon: Icons.assignment_turned_in_outlined,
      routeName: Routes.supplierFulfilmentScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_addresses',
      icon: Icons.location_on_outlined,
      routeName: Routes.addressesScreen,
    ),
    SupplierOperationItem(
      titleKey: 'supplier_op_kyc',
      icon: Icons.verified_user_outlined,
      routeName: Routes.supplierKycScreen,
    ),
  ];
}
