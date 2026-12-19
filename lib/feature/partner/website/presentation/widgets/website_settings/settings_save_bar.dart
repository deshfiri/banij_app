import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Bottom bar of Website settings: whether there are unsaved changes,
/// Discard, and Save settings.
class SettingsSaveBar extends StatelessWidget {
  final bool dirty;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  const SettingsSaveBar({
    super.key,
    required this.dirty,
    required this.saving,
    required this.onSave,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final color = dirty ? warningYellow : successGreen;
    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        border: Border(top: BorderSide(color: AppColorsTheme.borderColor(context))),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12.r, offset: const Offset(0, -3)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(dirty ? Icons.edit_note_rounded : Icons.cloud_done_rounded, size: 16.sp, color: color),
                        UIHelper.horizontalSpace(5.w),
                        Flexible(
                          child: Text(
                            (dirty ? 'Unsaved changes' : 'All changes saved').tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800, color: color),
                          ),
                        ),
                      ],
                    ),
                    if (dirty)
                      GestureDetector(
                        onTap: saving ? null : onDiscard,
                        child: Padding(
                          padding: EdgeInsets.only(top: 3.h),
                          child: Text(
                            'Discard'.tr,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              color: AppColorsTheme.textMutedColor(context),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              SizedBox(
                width: 170.w,
                child: GradientButton(
                  label: 'Save settings'.tr,
                  height: 46.h,
                  fontSize: 14.sp,
                  isLoading: saving,
                  onPressed: onSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
