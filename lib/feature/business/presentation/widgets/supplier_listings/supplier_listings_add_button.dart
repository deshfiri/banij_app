import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';

/// The round orange "+" that starts a new listing request.
class SupplierListingsAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SupplierListingsAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: 'supplier_listings_new'.tr,
      shape: const CircleBorder(),
      backgroundColor: primaryOrange,
      foregroundColor: Colors.white,
      elevation: 4,
      child: Semantics(
        label: 'supplier_listings_new'.tr,
        button: true,
        child: const Icon(Icons.add_rounded, size: 26),
      ),
    );
  }
}
