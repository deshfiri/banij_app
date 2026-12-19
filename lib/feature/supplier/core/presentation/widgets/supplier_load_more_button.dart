import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';

/// "Load more" under a paged supplier list: a spinner while [isLoading],
/// "Retry" after a [failed] page.
class SupplierLoadMoreButton extends StatelessWidget {
  final bool isLoading;
  final bool failed;
  final VoidCallback onLoadMore;

  const SupplierLoadMoreButton({
    super.key,
    required this.isLoading,
    required this.failed,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: isLoading ? null : onLoadMore,
        style: TextButton.styleFrom(foregroundColor: primaryOrange),
        icon: isLoading
            ? SizedBox(width: 16.w, height: 16.w, child: const CircularProgressIndicator(strokeWidth: 2))
            : Icon(failed ? Icons.refresh_rounded : Icons.expand_more_rounded),
        label: Text(failed ? 'Retry'.tr : 'supplier_payables_load_more'.tr),
      ),
    );
  }
}
