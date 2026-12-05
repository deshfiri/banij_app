import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Below the last offer: "Load more", "Retry" when [failed], or a spinner
/// while [isLoading].
class SupplierOfferListFooter extends StatelessWidget {
  final bool isLoading;
  final bool failed;
  final VoidCallback onTap;

  const SupplierOfferListFooter({
    super.key,
    required this.isLoading,
    required this.failed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: isLoading
            ? SizedBox(
                width: 16.w,
                height: 16.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(failed ? Icons.refresh_rounded : Icons.expand_more_rounded),
        label: Text(failed ? 'Retry'.tr : 'supplier_my_products_load_more'.tr),
      ),
    );
  }
}
