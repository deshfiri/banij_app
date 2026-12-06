import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/hero_page_header.dart';
import '../../../../../constants/color.dart';

/// The round add button at the bottom of Payout methods; adding a method
/// is not available yet, so it is shown disabled.
class SupplierAddMethodButton extends StatelessWidget {
  const SupplierAddMethodButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);

    return Semantics(
      label: 'add_payout_method'.tr,
      button: true,
      enabled: false,
      child: SizedBox(
        width: 56 * scale,
        height: 56 * scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: primaryOrange,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withValues(alpha: 0.3),
                blurRadius: 12 * scale,
                offset: Offset(0, 4 * scale),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.add_rounded,
              size: 28 * scale,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
