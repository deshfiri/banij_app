import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/custom_field_label.dart';
import '../../../../../common_widget/gradient_button.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../model/website_settings_models.dart';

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
            child: Text(errorText!, style: TextStyle(fontSize: 12.sp, color: Colors.redAccent)),
          ),
      ],
    );
  }
}

/// Bottom sheet to choose a colour: a palette of shop-friendly colours and
/// a hex field. Returns lowercase `#rrggbb`, or null when closed.
class SettingsColorSheet extends StatefulWidget {
  final String title;
  final String initial;

  const SettingsColorSheet({super.key, required this.title, required this.initial});

  static Future<String?> show(BuildContext context, {required String title, required String initial}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsColorSheet(title: title, initial: initial),
    );
  }

  static const palette = [
    '#111827', '#1f2937', '#374151', '#6b7280',
    '#b91c1c', '#dc2626', '#e11d48', '#db2777',
    '#ea580c', '#f97316', '#f59e0b', '#ca8a04',
    '#16a34a', '#059669', '#0d9488', '#0891b2',
    '#2563eb', '#4f46e5', '#7c3aed', '#9333ea',
  ];

  @override
  State<SettingsColorSheet> createState() => _SettingsColorSheetState();
}

class _SettingsColorSheetState extends State<SettingsColorSheet> {
  late String _selected = WebsiteColors.normalise(widget.initial) ?? WebsiteColors.defaultPrimary;
  late final TextEditingController _hex = TextEditingController(text: _selected.substring(1));
  String? _error;

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _choose(String hex) {
    setState(() {
      _selected = hex;
      _error = null;
      _hex.text = hex.substring(1);
    });
  }

  void _typed(String text) {
    final hex = WebsiteColors.normalise(text);
    setState(() {
      if (hex != null) _selected = hex;
      _error = text.length == 6 && hex == null ? 'Use six hex digits, for example 1f2937.'.tr : null;
    });
  }

  void _apply() {
    final hex = WebsiteColors.normalise(_hex.text);
    if (hex == null) {
      setState(() => _error = 'Use six hex digits, for example 1f2937.'.tr);
      return;
    }
    Navigator.pop(context, hex);
  }

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final color = WebsiteColors.toColor(_selected);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColorsTheme.borderColor(context),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                UIHelper.verticalSpace(14.h),
                Text(widget.title, style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w900, color: main)),
                UIHelper.verticalSpace(14.h),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 64.h,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16.r)),
                  child: Text(
                    _selected.toUpperCase(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: WebsiteColors.onColor(color),
                    ),
                  ),
                ),
                UIHelper.verticalSpace(16.h),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 5,
                  mainAxisSpacing: 10.w,
                  crossAxisSpacing: 10.w,
                  children: [
                    for (final hex in SettingsColorSheet.palette)
                      _Swatch(hex: hex, selected: hex == _selected, onTap: () => _choose(hex)),
                  ],
                ),
                UIHelper.verticalSpace(16.h),
                TextField(
                  controller: _hex,
                  onChanged: _typed,
                  onSubmitted: (_) => _apply(),
                  maxLength: 6,
                  textCapitalization: TextCapitalization.none,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]'))],
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: main),
                  decoration: InputDecoration(
                    counterText: '',
                    isDense: true,
                    filled: true,
                    fillColor: AppColorsTheme.inputFill(context),
                    labelText: 'Hex code'.tr,
                    labelStyle: TextStyle(color: muted),
                    errorText: _error,
                    prefixText: '#  ',
                    prefixStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: muted),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: primaryOrange, width: 1.5),
                    ),
                  ),
                ),
                UIHelper.verticalSpace(16.h),
                GradientButton(label: 'Use this colour'.tr, height: 48.h, onPressed: _apply),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final String hex;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({required this.hex, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = WebsiteColors.toColor(hex);
    return Semantics(
      button: true,
      selected: selected,
      label: hex,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? AppColorsTheme.textMainColor(context)
                  : AppColorsTheme.textMutedColor(context).withValues(alpha: 0.25),
              width: selected ? 2.5 : 1,
            ),
          ),
          child: selected ? Icon(Icons.check_rounded, size: 18.sp, color: WebsiteColors.onColor(color)) : null,
        ),
      ),
    );
  }
}
