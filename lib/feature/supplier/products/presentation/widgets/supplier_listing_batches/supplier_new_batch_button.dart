import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/circular_add_button.dart';

/// The round orange "+" that starts a new batch.
class SupplierNewBatchButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SupplierNewBatchButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CircularAddButton(tooltip: 'supplier_batches_new'.tr, onPressed: onPressed);
  }
}
