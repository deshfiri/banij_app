import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import 'auth_components.dart';

/// Back + continue bar pinned to the bottom of the sign-up and KYC forms,
/// on the dashboard forms' bottom-bar surface (card colour, rounded top,
/// soft orange shadow; a 720 column on tablets).
class AuthBottomNavigationBar extends StatelessWidget {
  final String? backLabel;
  final String continueLabel;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final bool isLoading;

  const AuthBottomNavigationBar({
    super.key,
    this.backLabel,
    required this.continueLabel,
    required this.onBack,
    required this.onContinue,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        border: Border(top: BorderSide(color: AppColorsTheme.borderColor(context))),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.4) : primaryOrange.withValues(alpha: 0.1),
            blurRadius: 18.r,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: AuthOutlinedButton(
                      label: backLabel ?? 'back'.tr,
                      icon: Icons.arrow_back_rounded,
                      onPressed: onBack,
                    ),
                  ),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    flex: 2,
                    child: GradientButton(
                      label: continueLabel,
                      trailingIcon: Icons.arrow_forward_rounded,
                      height: 50.h,
                      isLoading: isLoading,
                      onPressed: onContinue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
