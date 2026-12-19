import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/color.dart';

/// The small spinner after the last item of a paged partner list while
/// more pages remain.
class PartnerLoadMoreSpinner extends StatelessWidget {
  /// Space around the spinner; `EdgeInsets.all(16.w)` when null.
  final EdgeInsetsGeometry? padding;

  const PartnerLoadMoreSpinner({super.key, this.padding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.all(16.w),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: primaryOrange)),
    );
  }
}
