import 'package:flutter/material.dart';

import '../../../../../../common_widget/empty_state_widget.dart';

/// [message] filling the list area when no batch is shown; it still pulls
/// to refresh.
class SupplierBatchesEmpty extends StatelessWidget {
  final String message;

  const SupplierBatchesEmpty({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: EmptyStateWidget(
            icon: Icons.layers_outlined,
            message: message,
          ),
        ),
      ),
    );
  }
}
