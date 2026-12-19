import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../widgets/auth_components.dart';

/// The sign-in screen's footer: "New to the platform?" between two rules,
/// a full-width outlined button to sign up (as a partner or a supplier,
/// following the account type picked), and a short note that sign-in is
/// secure.
class LoginSignUpFooter extends StatelessWidget {
  final bool isSupplier;
  final VoidCallback onSignUp;

  const LoginSignUpFooter({super.key, required this.isSupplier, required this.onSignUp});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final rule = Expanded(
      child: Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context).withValues(alpha: 0.7)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            rule,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                (isSupplier ? 'become_supplier_prompt' : 'new_platform').tr.trim(),
                style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w500, color: muted),
              ),
            ),
            rule,
          ],
        ),
        UIHelper.verticalSpace(14.h),
        AuthOutlinedButton(
          label: (isSupplier ? 'become_supplier' : 'create_account').tr,
          icon: isSupplier ? Icons.storefront_outlined : Icons.person_add_alt_1_outlined,
          radius: 14,
          onPressed: onSignUp,
        ),
        UIHelper.verticalSpace(16.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user_outlined, size: 13.sp, color: successGreen),
            UIHelper.horizontalSpace(5.w),
            Flexible(
              child: Text(
                'login_secure_note'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
