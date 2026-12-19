import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/empty_state_widget.dart';

/// "No listing requests yet", or "No matching listings" while
/// [isSearching]; it fills the space and can still be pulled to refresh.
class SupplierListingsEmpty extends StatelessWidget {
  final bool isSearching;

  const SupplierListingsEmpty({super.key, required this.isSearching});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: EmptyStateWidget(
            icon: Icons.assignment_outlined,
            message: isSearching
                ? 'No matching listings'.tr
                : 'No listing requests yet'.tr,
          ),
        ),
      ),
    );
  }
}
