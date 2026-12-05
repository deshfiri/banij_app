import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';

/// The round "+" button that starts a new batch.
class SupplierNewBatchButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SupplierNewBatchButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: 'supplier_batches_new'.tr,
      shape: const CircleBorder(),
      backgroundColor: primaryOrange,
      foregroundColor: Colors.white,
      elevation: 4,
      child: Semantics(
        label: 'supplier_batches_new'.tr,
        button: true,
        child: const Icon(Icons.add_rounded, size: 26),
      ),
    );
  }
}
