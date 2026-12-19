import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';

/// "Discard changes?" when leaving a form with unsaved edits.
class DiscardChangesDialog {
  DiscardChangesDialog._();

  /// True when the person chose to discard.
  static Future<bool> confirm(BuildContext context) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(dialogContext),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          'Discard changes?',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: AppColorsTheme.textMainColor(dialogContext),
          ),
        ),
        content: Text(
          'Your changes haven\'t been saved.',
          style: TextStyle(fontSize: 13.5.sp, color: AppColorsTheme.textMutedColor(dialogContext)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Keep editing',
              style: TextStyle(fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(dialogContext)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Discard',
              style: TextStyle(fontWeight: FontWeight.w800, color: errorRed),
            ),
          ),
        ],
      ),
    );
    return discard ?? false;
  }
}
