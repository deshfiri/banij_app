import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/circular_add_button.dart';

/// The round orange "+" that starts a new listing request.
class SupplierListingsAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SupplierListingsAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CircularAddButton(tooltip: 'supplier_listings_new'.tr, onPressed: onPressed);
  }
}
