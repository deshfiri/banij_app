import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/hero_style.dart';
import '../../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/accent_strip_card.dart';
import 'profile_avatar.dart';
import 'profile_format.dart';
import 'profile_photo_sheet.dart';

/// Top of the profile, in a strip card ([AccentStripCard]): orange cover
/// band, the photo (camera badge to change it) overlapping it, name, email,
/// status / role chips and "Edit profile".
class ProfileHeaderCard extends StatelessWidget {
  final String? name;
  final String? email;
  final String? status;
  final List<String> roles;
  final VoidCallback onEdit;

  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.email,
    required this.onEdit,
    this.status,
    this.roles = const [],
  });

  static const double _radius = 22;

  @override
  Widget build(BuildContext context) {
    final coverHeight = 76.h;
    const avatarSize = 96.0;
    final hasStatus = status != null && status!.isNotEmpty;

    return AccentStripCard(
      radius: _radius,
      padding: EdgeInsets.zero,
      // The cover band is cut just inside the card's border.
      child: ClipRRect(
        borderRadius: BorderRadius.circular((_radius - 1).r),
        child: Stack(
          // Centres the column (a loose Stack would pin it to the left).
          alignment: Alignment.topCenter,
          children: [
            _CoverBand(height: coverHeight),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, coverHeight - avatarSize.w / 2, 16.w, 18.h),
              child: Column(
                children: [
                  ProfileAvatar(name: name ?? '', size: avatarSize, onEditPhoto: () => ProfilePhotoSheet.show(context)),
                  UIHelper.verticalSpace(12.h),
                  Text(
                    name ?? 'acc_not_set'.tr,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                  if (email != null) ...[
                    UIHelper.verticalSpace(3.h),
                    Text(
                      email!,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
                    ),
                  ],
                  if (hasStatus || roles.isNotEmpty) ...[
                    UIHelper.verticalSpace(12.h),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [
                        if (hasStatus)
                          ToneBadge(label: profileHumanize(status!.toLowerCase().tr), tone: profileTone(status)),
                        for (final role in roles) _RoleChip(label: role),
                      ],
                    ),
                  ],
                  UIHelper.verticalSpace(16.h),
                  _EditProfileButton(onTap: onEdit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The brand gradient with two soft circles.
class _CoverBand extends StatelessWidget {
  final double height;

  const _CoverBand({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: HeroStyle.gradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -30.h, right: -20.w, child: _circle(110.w, 0.12)),
          Positioned(bottom: -26.h, left: 26.w, child: _circle(64.w, 0.08)),
        ],
      ),
    );
  }

  static Widget _circle(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );
}

/// Orange outlined pill: "Edit profile".
class _EditProfileButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditProfileButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42.h,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(Icons.edit_outlined, size: 16.sp),
        label: Text(
          'prof_edit_profile'.tr,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          backgroundColor: primaryOrange.withValues(alpha: 0.06),
          side: BorderSide(color: primaryOrange.withValues(alpha: 0.5)),
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        ),
      ),
    );
  }
}

/// Neutral pill for a role ("Retailer", "Supplier"…).
class _RoleChip extends StatelessWidget {
  final String label;

  const _RoleChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.work_outline_rounded, size: 12.sp, color: AppColorsTheme.textMutedColor(context)),
          UIHelper.horizontalSpace(4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
