import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../helpers/all_routes.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../../networks/api_access.dart';
import '../../../../../providers/account_provider.dart';
import '../../../../supplier/account/presentation/widgets/supplier_profile_view.dart';
import 'account_ui.dart';
import 'profile/partner_profile_view.dart';

/// Account › Profile: the profile card (photo, name, email, status and
/// roles, "Edit profile"), the details on file and the delete-account
/// block. Partners see their personal and account details (`/auth/me`);
/// suppliers their business details (`/supplier/profile`). "Edit profile"
/// opens its own screen; the camera on the photo changes it here.
class AccountProfileSection extends StatefulWidget {
  final AccountProvider accountProvider;
  final bool isSupplier;

  const AccountProfileSection({super.key, required this.accountProvider, this.isSupplier = false});

  @override
  State<AccountProfileSection> createState() => _AccountProfileSectionState();
}

class _AccountProfileSectionState extends State<AccountProfileSection> {
  @override
  void initState() {
    super.initState();
    // Load the details if no other screen has yet; a failure leaves the
    // rows "Not set".
    if (widget.isSupplier) {
      supplierProfileRxObj.ensureProfile().ignore();
    } else {
      if (!currentUserRxObj.getCurrentUserData.hasValue) currentUserRxObj.fetchCurrentUser();
    }
  }

  void _openEditProfile() => Navigator.pushNamed(context, Routes.editProfileScreen);

  @override
  Widget build(BuildContext context) {
    final provider = widget.accountProvider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.isSupplier)
          SupplierProfileView(accountProvider: provider, onEdit: _openEditProfile)
        else
          PartnerProfileView(accountProvider: provider, onEdit: _openEditProfile),
        UIHelper.verticalSpace(16.h),
        AccountSectionCard(
          title: 'prof_danger_zone'.tr,
          child: AccountSettingTile(
            icon: Icons.delete_outline_rounded,
            title: 'Delete Account'.tr,
            subtitle:
                provider.deletionInfo?.message ??
                provider.deletionInfo?.deletionRequest?.status ??
                'delete_account_desc'.tr,
            isDanger: true,
            onTap: () => Navigator.pushNamed(context, Routes.deleteAccountScreen),
          ),
        ),
      ],
    );
  }
}
