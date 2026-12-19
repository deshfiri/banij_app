import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_kyc_model.dart';

/// What the round asks for, one row each with dividers between: a green
/// tick once something is given (an open circle until then), the name, the
/// instructions, and "Optional" for one that is not required.
class SupplierKycRequirementList extends StatelessWidget {
  final List<SupplierKycRequirement> requirements;

  const SupplierKycRequirementList({super.key, required this.requirements});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < requirements.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context)),
          _RequirementRow(requirement: requirements[i]),
        ],
      ],
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final SupplierKycRequirement requirement;

  const _RequirementRow({required this.requirement});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final instructions = requirement.instructions;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            requirement.isProvided ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 20.sp,
            color: requirement.isProvided ? successGreen : muted,
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        requirement.name,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                    if (!requirement.isRequired) ...[
                      UIHelper.horizontalSpace(8.w),
                      Text('kyc_optional'.tr, style: TextStyle(fontSize: 11.sp, color: muted)),
                    ],
                  ],
                ),
                if (instructions != null) ...[
                  UIHelper.verticalSpace(2.h),
                  Text(instructions, style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: muted)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
