import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// "[label]: [value]" in small muted text; nothing when [value] is empty.
class SupplierPayableMetaLine extends StatelessWidget {
  final String label;
  final String value;

  const SupplierPayableMetaLine({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Text(
      '$label: $value',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.sp,
        color: AppColorsTheme.textMutedColor(context),
      ),
    );
  }
}
