import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_settings_models.dart';
import 'settings_color_sheet.dart';

export 'settings_color_sheet.dart' show SettingsColorSheet;

/// A storefront colour: swatch and `#rrggbb`; tapping opens
/// [SettingsColorSheet].
class SettingsColorField extends StatelessWidget {
  final String label;
  final String value;
  final String? errorText;
  final ValueChanged<String> onChanged;

  const SettingsColorField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _pick(BuildContext context) async {
    final picked = await SettingsColorSheet.show(context, title: label, initial: value);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final color = WebsiteColors.toColor(value);
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomFieldLabel(label: label, isRequired: true),
        Material(
          color: AppColorsTheme.inputFill(context),
          borderRadius: BorderRadius.circular(10.r),
          child: InkWell(
            onTap: () => _pick(context),
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.fromLTRB(8.w, 8.h, 10.w, 8.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: hasError ? Colors.redAccent : AppColorsTheme.borderColor(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8.r),
                      // Visible on either theme, even for very dark or light colours.
                      border: Border.all(color: AppColorsTheme.textMutedColor(context).withValues(alpha: 0.35)),
                    ),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Text(
                      value.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                  ),
                  Icon(Icons.colorize_rounded, size: 17.sp, color: AppColorsTheme.textMutedColor(context)),
                ],
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 6.h, left: 4.w),
            child: Text(
              errorText!,
              style: TextStyle(fontSize: 12.sp, color: Colors.redAccent),
            ),
          ),
      ],
    );
  }
}
