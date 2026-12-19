import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';

/// Label and a value with a copy button.
class IntegrationCopyRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  final VoidCallback onCopy;

  const IntegrationCopyRow({
    super.key,
    required this.label,
    required this.value,
    required this.onCopy,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Container(
      padding: EdgeInsets.only(left: 12.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Text(
            '$label  ',
            style: TextStyle(fontSize: 11.sp, color: muted),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                fontFamily: mono ? 'monospace' : null,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Copy'.tr,
            onPressed: onCopy,
            icon: Icon(Icons.copy_rounded, size: 16.sp, color: primaryOrange),
          ),
        ],
      ),
    );
  }
}
