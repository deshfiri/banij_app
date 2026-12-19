import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_checkbox_tile.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/sign_up_provider.dart';
import '../../../../../shared/auth/presentation/widgets/auth_section_card.dart';

/// Sign-up "Terms & privacy" card: the two acceptance checkboxes.
class RegisterAgreementsSection extends StatelessWidget {
  final SignUpProvider provider;

  const RegisterAgreementsSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return AuthSectionCard(
      icon: Icons.verified_user_outlined,
      title: 'register_agreements_title'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomCheckboxTile(
            value: provider.acceptTerms,
            onChanged: provider.setAcceptTerms,
            label: 'accept_terms'.tr,
          ),
          UIHelper.verticalSpace(10.h),
          CustomCheckboxTile(
            value: provider.acceptPrivacy,
            onChanged: provider.setAcceptPrivacy,
            label: 'accept_privacy'.tr,
          ),
        ],
      ),
    );
  }
}
