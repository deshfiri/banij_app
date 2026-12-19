import 'package:flutter/material.dart';

import '../../../../../../constants/color.dart';

/// Icon + accent colour for an address type: partner business /
/// operational / shipping, supplier registered / pickup / return. Shared by
/// the address list and the add/edit form; every type uses the brand
/// orange, the icon tells them apart. Business and registered use the
/// storefront.
(IconData, Color) addressTypeStyle(String type) => switch (type.toLowerCase()) {
  'operational' => (Icons.warehouse_rounded, primaryOrange),
  'shipping' => (Icons.local_shipping_rounded, primaryOrange),
  'pickup' => (Icons.inventory_2_rounded, primaryOrange),
  'return' => (Icons.assignment_return_rounded, primaryOrange),
  _ => (Icons.storefront_rounded, primaryOrange),
};
