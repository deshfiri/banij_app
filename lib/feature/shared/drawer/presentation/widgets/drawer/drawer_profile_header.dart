import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/status_pill_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../constants/image_const.dart';
import '../../../../../../helpers/auth_routing.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../networks/api_access.dart';
import '../../../../../supplier/account/presentation/widgets/supplier_identity_builder.dart';
import '../../../../dashboard/model/current_user_model.dart';

/// Hero profile header for the orange gradient drawer: the business (or
/// person), email and status. A partner's comes from `/auth/me`; a
/// supplier's from the supplier profile and account, so it follows Edit
/// profile.
class DrawerProfileHeader extends StatelessWidget {
  const DrawerProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    if (AuthRouting.hasSupplierSession) {
      return SupplierIdentityBuilder(
        builder: (context, identity) => _DrawerProfileCard(
          title: identity.businessName ?? identity.name,
          subtitle: identity.email,
          status: identity.statusLabel,
        ),
      );
    }
    return StreamBuilder(
      stream: currentUserRxObj.getCurrentUserData,
      builder: (context, snapshot) {
        final user = snapshot.data is CurrentUserModel ? (snapshot.data as CurrentUserModel).data : null;
        final business = user?.businessAccount;
        final status = business?.status;
        return _DrawerProfileCard(
          title: _firstNonEmpty([business?.name, user?.name]),
          subtitle: _firstNonEmpty([user?.email, user?.mobile]),
          status: status == null || status.isEmpty ? null : status.toLowerCase().tr.capitalizeFirst ?? status,
        );
      },
    );
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}

/// The translucent card: logo, avatar, title, subtitle and status pill.
class _DrawerProfileCard extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final String? status;

  const _DrawerProfileCard({required this.title, required this.subtitle, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 18.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12.r, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(whiteLogo, width: 96.w, height: 30.h, fit: BoxFit.contain),
          UIHelper.verticalSpace(16.h),
          Row(
            children: [
              _BusinessAvatar(name: title),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? '—',
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w900, color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      UIHelper.verticalSpace(2.h),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (status != null && status!.isNotEmpty) ...[UIHelper.verticalSpace(12.h), StatusPillWidget(label: status!)],
        ],
      ),
    );
  }
}

/// White circle avatar with initial or storefront icon.
class _BusinessAvatar extends StatelessWidget {
  final String? name;

  const _BusinessAvatar({this.name});

  @override
  Widget build(BuildContext context) {
    final initial = (name == null || name!.isEmpty) ? null : name!.characters.first.toUpperCase();

    return Container(
      width: 44.w,
      height: 44.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6.r, offset: const Offset(0, 2)),
        ],
      ),
      child: initial == null
          ? Icon(Icons.storefront_rounded, color: primaryOrange, size: 22.sp)
          : Text(
              initial,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: primaryOrange),
            ),
    );
  }
}
