import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_settings_models.dart';
import '../../controllers/settings_color_controller.dart';

/// Bottom sheet to choose a colour: a palette of shop-friendly colours and
/// a hex field. Returns lowercase `#rrggbb`, or null when closed. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// for [initial].
class SettingsColorSheet extends StatelessWidget {
  final String title;
  final String initial;
  final SettingsColorController? controller;

  const SettingsColorSheet({super.key, required this.title, required this.initial, this.controller});

  static Future<String?> show(BuildContext context, {required String title, required String initial}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsColorSheet(title: title, initial: initial),
    );
  }

  // dart format off
  static const palette = [
    '#111827', '#1f2937', '#374151', '#6b7280',
    '#b91c1c', '#dc2626', '#e11d48', '#db2777',
    '#ea580c', '#f97316', '#f59e0b', '#ca8a04',
    '#16a34a', '#059669', '#0d9488', '#0891b2',
    '#2563eb', '#4f46e5', '#7c3aed', '#9333ea',
  ];
  // dart format on

  @override
  Widget build(BuildContext context) {
    final view = _SettingsColorView(title: title);
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: view);
    }
    return ChangeNotifierProvider(create: (_) => SettingsColorController(initial), child: view);
  }
}

/// The sheet's content, rebuilt as the colour or the error changes.
class _SettingsColorView extends StatelessWidget {
  final String title;

  const _SettingsColorView({required this.title});

  /// Closes with the field's colour, or shows why it is not one.
  void _apply(BuildContext context) {
    final hex = context.read<SettingsColorController>().apply();
    if (hex != null) Navigator.pop(context, hex);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsColorController>();
    final selected = controller.selected;
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final color = WebsiteColors.toColor(selected);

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
                Text(
                  title,
                  style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w900, color: main),
                ),
                UIHelper.verticalSpace(14.h),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 64.h,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16.r)),
                  child: Text(
                    selected.toUpperCase(),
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
                      _Swatch(hex: hex, selected: hex == selected, onTap: () => controller.choose(hex)),
                  ],
                ),
                UIHelper.verticalSpace(16.h),
                TextField(
                  controller: controller.hex,
                  onChanged: controller.typed,
                  onSubmitted: (_) => _apply(context),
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
                    errorText: controller.error,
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
                GradientButton(label: 'Use this colour'.tr, height: 48.h, onPressed: () => _apply(context)),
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
