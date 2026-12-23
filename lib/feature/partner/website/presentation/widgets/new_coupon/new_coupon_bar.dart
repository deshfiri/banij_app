import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Bottom bar of the coupon form: Cancel beside [saveLabel].
class NewCouponBar extends StatelessWidget {
  final String saveLabel;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const NewCouponBar({super.key, required this.saveLabel, required this.onCancel, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        border: Border(top: BorderSide(color: AppColorsTheme.borderColor(context))),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12.r, offset: const Offset(0, -3)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
          child: CouponSheetButtons(
            confirmLabel: saveLabel,
            onCancel: onCancel,
            onConfirm: onSave,
          ),
        ),
      ),
    );
  }
}

/// Cancel beside a wider orange [confirmLabel] button, which is faded and
/// inert while [onConfirm] is null.
class CouponSheetButtons extends StatelessWidget {
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback? onConfirm;

  const CouponSheetButtons({
    super.key,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final height = 46.h;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(
            height: height,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColorsTheme.textMainColor(context),
                side: BorderSide(color: AppColorsTheme.borderColor(context)),
                shape: const StadiumBorder(),
              ),
              child: Text('Cancel'.tr, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800)),
            ),
          ),
        ),
        UIHelper.horizontalSpace(10.w),
        Expanded(
          flex: 3,
          child: Opacity(
            opacity: onConfirm == null ? 0.45 : 1,
            child: IgnorePointer(
              ignoring: onConfirm == null,
              child: GradientButton(
                label: confirmLabel,
                height: height,
                fontSize: 14.sp,
                onPressed: onConfirm ?? () {},
              ),
            ),
          ),
        ),
      ],
    );
  }
}
