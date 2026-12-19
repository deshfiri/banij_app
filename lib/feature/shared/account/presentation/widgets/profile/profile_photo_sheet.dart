import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/profile_photo_provider.dart';

enum _PhotoAction { camera, gallery, remove }

/// Bottom sheet to change the profile photo: take one, choose one, or
/// remove it. Applies the choice straight away, with a toast.
class ProfilePhotoSheet {
  ProfilePhotoSheet._();

  static Future<void> show(BuildContext context) async {
    final photos = context.read<ProfilePhotoProvider>();
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PhotoSheetBody(hasPhoto: photos.hasPhoto),
    );
    switch (action) {
      case _PhotoAction.camera:
        if (await photos.pickPhoto(ImageSource.camera)) ToastUtil.showSuccessMessage('Profile photo updated');
      case _PhotoAction.gallery:
        if (await photos.pickPhoto(ImageSource.gallery)) ToastUtil.showSuccessMessage('Profile photo updated');
      case _PhotoAction.remove:
        await photos.removePhoto();
        ToastUtil.showSuccessMessage('Profile photo removed');
      case null:
        break;
    }
  }
}

class _PhotoSheetBody extends StatelessWidget {
  final bool hasPhoto;

  const _PhotoSheetBody({required this.hasPhoto});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColorsTheme.borderColor(context),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              UIHelper.verticalSpace(16.h),
              Text(
                'Profile photo',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(2.h),
              Text(
                'Your photo is kept on this device.',
                style: TextStyle(fontSize: 12.sp, color: AppColorsTheme.textMutedColor(context)),
              ),
              UIHelper.verticalSpace(12.h),
              _ActionTile(
                icon: Icons.photo_camera_outlined,
                label: 'Take a photo',
                onTap: () => Navigator.pop(context, _PhotoAction.camera),
              ),
              _ActionTile(
                icon: Icons.photo_library_outlined,
                label: 'Choose from gallery',
                onTap: () => Navigator.pop(context, _PhotoAction.gallery),
              ),
              if (hasPhoto)
                _ActionTile(
                  icon: Icons.delete_outline_rounded,
                  label: 'Remove photo',
                  isDanger: true,
                  onTap: () => Navigator.pop(context, _PhotoAction.remove),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One option: tinted icon tile and label.
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDanger;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.onTap, this.isDanger = false});

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? errorRed : primaryOrange;
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r)),
              child: Icon(icon, size: 20.sp, color: color),
            ),
            UIHelper.horizontalSpace(12.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: isDanger ? errorRed : AppColorsTheme.textMainColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
