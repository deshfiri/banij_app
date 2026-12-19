import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/circular_add_button.dart';

/// The round add button at the bottom of Payout methods; adding a method
/// is not available yet, so it does nothing when tapped.
class SupplierAddMethodButton extends StatelessWidget {
  const SupplierAddMethodButton({super.key});

  @override
  Widget build(BuildContext context) {
    return CircularAddButton(tooltip: 'add_payout_method'.tr, onPressed: null);
  }
}
