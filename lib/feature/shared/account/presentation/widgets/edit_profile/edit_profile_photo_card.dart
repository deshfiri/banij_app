import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/form/form_field_note.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/profile_photo_provider.dart';
import '../../../../dashboard/presentation/widgets/accent_strip_card.dart';
import '../profile/profile_avatar.dart';
import '../profile/profile_photo_sheet.dart';

/// Edit profile › photo: the large avatar (camera badge), the name as it
/// will read, and Add / Change photo. The photo stays on this device.
class EditProfilePhotoCard extends StatelessWidget {
  final String name;
  final String? subtitle;

  const EditProfilePhotoCard({super.key, required this.name, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final hasPhoto = context.watch<ProfilePhotoProvider?>()?.hasPhoto ?? false;
    void openSheet() => ProfilePhotoSheet.show(context);

    return SizedBox(
      width: double.infinity,
      child: AccentStripCard(
        radius: 18,
        padding: EdgeInsets.fromLTRB(16.w, 22.h, 16.w, 16.h),
        child: Column(
          children: [
            ProfileAvatar(name: name, size: 108, onEditPhoto: openSheet),
            UIHelper.verticalSpace(12.h),
            Text(
              name.isEmpty ? 'Your name' : name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            if (subtitle != null) ...[
              UIHelper.verticalSpace(2.h),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
              ),
            ],
            UIHelper.verticalSpace(14.h),
            SizedBox(
              height: 38.h,
              child: TextButton.icon(
                onPressed: openSheet,
                icon: Icon(Icons.photo_camera_outlined, size: 17.sp),
                label: Text(
                  hasPhoto ? 'Change photo' : 'Add photo',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: primaryOrange,
                  backgroundColor: primaryOrange.withValues(alpha: 0.08),
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                ),
              ),
            ),
            UIHelper.verticalSpace(12.h),
            const FormFieldNote(text: 'Your photo is kept on this device and shows wherever your avatar appears.'),
          ],
        ),
      ),
    );
  }
}
