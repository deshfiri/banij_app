import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../helpers/ui_helpers.dart';
import '../../../../../networks/api_access.dart';
import '../../../../../providers/account_provider.dart';
import '../../../../shared/account/presentation/widgets/account_ui.dart';
import '../../../../shared/account/presentation/widgets/profile/profile_format.dart';
import '../../../../shared/account/presentation/widgets/profile/profile_header_card.dart';
import '../../../../shared/account/presentation/widgets/profile/profile_info_tile.dart';
import '../../model/supplier_profile_model.dart';

/// Supplier profile: the header card (contact person and email) and the
/// business details on file (`/supplier/profile`).
class SupplierProfileView extends StatelessWidget {
  final AccountProvider accountProvider;
  final VoidCallback onEdit;

  const SupplierProfileView({super.key, required this.accountProvider, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SupplierProfileModel>(
      stream: supplierProfileRxObj.profileData,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final name = profileFirstNonEmpty([profile?.contactPersonName, accountProvider.nameController.text]);
        final email = profileFirstNonEmpty([profile?.email, accountProvider.emailController.text]);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeaderCard(name: name, email: email, roles: const ['Supplier'], onEdit: onEdit),
            UIHelper.verticalSpace(16.h),
            AccountSectionCard(
              title: 'Business details',
              child: ProfileInfoList(
                rows: [
                  ProfileInfoTile(
                    icon: Icons.storefront_outlined,
                    label: 'Business name',
                    value: profile?.businessName,
                  ),
                  ProfileInfoTile(icon: Icons.tag_rounded, label: 'Reference', value: profile?.reference),
                  ProfileInfoTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Contact person',
                    value: profile?.contactPersonName,
                  ),
                  ProfileInfoTile(
                    icon: Icons.location_on_outlined,
                    label: 'Business address',
                    value: profile?.businessAddress,
                    maxLines: 3,
                  ),
                  ProfileInfoTile(icon: Icons.mail_outline_rounded, label: 'Email', value: email),
                  ProfileInfoTile(icon: Icons.phone_iphone_rounded, label: 'Mobile', value: profile?.mobile),
                  ProfileInfoTile(
                    icon: Icons.description_outlined,
                    label: 'Trade licence number',
                    value: profile?.tradeLicenceNumber,
                  ),
                  ProfileInfoTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'Tax ID (TIN)',
                    value: profile?.taxIdentificationNumber,
                  ),
                  ProfileInfoTile(
                    icon: Icons.translate_rounded,
                    label: 'Preferred language',
                    value: profile == null ? null : profileLanguageName(profile.locale),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
