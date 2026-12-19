import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/hero_shell.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../providers/profile_photo_provider.dart';

/// Large round avatar on a card: the profile photo, or the initials on the
/// orange gradient, in a ring the colour of the card. With [onEditPhoto], a
/// camera badge sits on the edge; a spinner covers it while a photo is
/// being picked.
class ProfileAvatar extends StatelessWidget {
  final String name;

  /// Unscaled diameter, ring included.
  final double size;
  final VoidCallback? onEditPhoto;

  const ProfileAvatar({super.key, required this.name, this.size = 92, this.onEditPhoto});

  @override
  Widget build(BuildContext context) {
    final photos = context.watch<ProfilePhotoProvider?>();
    final path = photos?.photoPath;
    final diameter = size.w;
    final initials = _Initials(name: name);

    return SizedBox.square(
      dimension: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: diameter,
            height: diameter,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.cardBg(context),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: primaryOrange.withValues(alpha: 0.25), blurRadius: 14.r, offset: const Offset(0, 5)),
              ],
            ),
            child: ClipOval(
              child: path == null
                  ? initials
                  : Image.file(File(path), fit: BoxFit.cover, errorBuilder: (_, _, _) => initials),
            ),
          ),
          if (photos?.isBusy == true)
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: Color(0x66000000), shape: BoxShape.circle),
                  child: Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
                ),
              ),
            ),
          if (onEditPhoto != null)
            Positioned(
              right: 0,
              bottom: size * 0.02,
              child: _CameraBadge(onTap: onEditPhoto!),
            ),
        ],
      ),
    );
  }
}

/// The initials (person icon when unknown) on the orange gradient.
class _Initials extends StatelessWidget {
  final String name;

  const _Initials({required this.name});

  @override
  Widget build(BuildContext context) {
    final initials = HeroAvatar.initialsOf(name);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        return Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [secondaryOrange, primaryOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: initials.isEmpty
              ? Icon(Icons.person_rounded, size: side * 0.45, color: Colors.white)
              : Text(
                  initials,
                  style: TextStyle(
                    fontSize: side * 0.33,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                    color: Colors.white,
                  ),
                ),
        );
      },
    );
  }
}

/// Orange camera button on the avatar's edge.
class _CameraBadge extends StatelessWidget {
  final VoidCallback onTap;

  const _CameraBadge({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Change profile photo',
      child: Material(
        color: primaryOrange,
        shape: CircleBorder(side: BorderSide(color: AppColorsTheme.cardBg(context), width: 3)),
        elevation: 2,
        shadowColor: primaryOrange.withValues(alpha: 0.4),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(7.w),
            child: Icon(Icons.photo_camera_rounded, size: 15.sp, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
