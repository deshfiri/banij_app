import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../networks/api_access.dart';
import '../../../../../../providers/account_provider.dart';
import '../../../../dashboard/model/current_user_model.dart';
import '../account_ui.dart';
import 'profile_format.dart';
import 'profile_header_card.dart';
import 'profile_info_tile.dart';

/// Partner profile: the header card, personal information (name, email,
/// mobile with verified badges, language) and account & security, from
/// `/auth/me` and the saved name / email.
class PartnerProfileView extends StatelessWidget {
  final AccountProvider accountProvider;
  final VoidCallback onEdit;

  const PartnerProfileView({super.key, required this.accountProvider, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: currentUserRxObj.getCurrentUserData,
      builder: (context, snapshot) {
        final user = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data : null;
        // The provider holds the latest saved values.
        final name = profileFirstNonEmpty([accountProvider.nameController.text, user?.name]);
        final email = profileFirstNonEmpty([accountProvider.emailController.text, user?.email]);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeaderCard(
              name: name,
              email: email,
              status: user?.businessAccount?.status,
              roles: profileRoleNames(user?.platformRoles),
              onEdit: onEdit,
            ),
            UIHelper.verticalSpace(16.h),
            AccountSectionCard(
              title: 'prof_personal_info'.tr,
              child: ProfileInfoList(
                rows: [
                  ProfileInfoTile(icon: Icons.person_outline_rounded, label: 'name'.tr, value: name),
                  ProfileInfoTile(
                    icon: Icons.mail_outline_rounded,
                    label: 'email_address'.tr,
                    value: email,
                    badge: profileVerifiedBadge(user?.emailVerified, hasValue: email != null),
                  ),
                  ProfileInfoTile(
                    icon: Icons.phone_iphone_rounded,
                    label: 'mobile_number'.tr,
                    value: user?.mobile,
                    badge: profileVerifiedBadge(user?.mobileVerified, hasValue: user?.mobile?.isNotEmpty == true),
                  ),
                  ProfileInfoTile(
                    icon: Icons.translate_rounded,
                    label: 'prof_language'.tr,
                    value: profileLanguageName(user?.locale),
                  ),
                ],
              ),
            ),
            UIHelper.verticalSpace(16.h),
            AccountSectionCard(
              title: 'prof_account_security'.tr,
              child: _AccountDetails(user: user),
            ),
          ],
        );
      },
    );
  }
}

/// Business name, account status, identity verification and two-factor.
class _AccountDetails extends StatelessWidget {
  final CurrentUserData? user;

  const _AccountDetails({required this.user});

  @override
  Widget build(BuildContext context) {
    final business = user?.businessAccount;
    final identity = user?.identityStatus;
    final twoFactor = user?.twoFactorEnabled;

    return ProfileInfoList(
      rows: [
        ProfileInfoTile(icon: Icons.storefront_outlined, label: 'business_name'.tr, value: business?.name),
        ProfileInfoTile(
          icon: Icons.badge_outlined,
          label: 'prof_account_status'.tr,
          value: null,
          badge: business?.status?.isNotEmpty == true
              ? ToneBadge(
                  label: profileHumanize(business!.status!.toLowerCase().tr),
                  tone: profileTone(business.status),
                )
              : null,
        ),
        ProfileInfoTile(
          icon: Icons.verified_user_outlined,
          label: 'identity_verification'.tr,
          value: null,
          badge: identity?.isNotEmpty == true
              ? ToneBadge(label: profileHumanize(identity!), tone: profileTone(identity))
              : null,
        ),
        ProfileInfoTile(
          icon: Icons.lock_outline_rounded,
          label: 'prof_two_factor'.tr,
          value: null,
          badge: twoFactor == null
              ? null
              : ToneBadge(label: twoFactor ? 'prof_on'.tr : 'prof_off'.tr, tone: twoFactor ? 'success' : 'neutral'),
        ),
      ],
    );
  }
}
