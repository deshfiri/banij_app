import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_settings_models.dart';
import '../../controllers/website_settings_controller.dart';
import 'settings_color_field.dart';

/// Information section: the shop's name, tagline and about text.
class SettingsInformationFields extends StatelessWidget {
  const SettingsInformationFields({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.read<WebsiteSettingsController>();
    return Column(
        children: [
          SettingsTextField(
            field: 'name',
            label: 'Website name'.tr,
            controller: c.name,
            isRequired: true,
            hint: 'e.g. Nasrin Fashion'.tr,
            validator: WebsiteSettingsRules.name,
          ),
          SettingsTextField(
            field: 'tagline',
            label: 'Tagline'.tr,
            controller: c.tagline,
            hint: 'One short line about your shop'.tr,
            maxLength: 160,
            counter: true,
          ),
          SettingsTextField(
            field: 'about',
            label: 'About the shop'.tr,
            controller: c.about,
            hint: 'What you sell, who you are, why customers can trust you'.tr,
            maxLength: 2000,
            counter: true,
            maxLines: 4,
            last: true,
          ),
        ],
    );
  }
}

/// Look section: storefront theme and the two brand colours.
class SettingsLookFields extends StatelessWidget {
  final List<WebsiteThemeOption> themes;

  const SettingsLookFields({super.key, required this.themes});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WebsiteSettingsController>();
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomFieldLabel(label: 'Theme'.tr, isRequired: true),
          Row(
            children: [
              for (var i = 0; i < themes.length; i++) ...[
                if (i > 0) UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: _ThemeTile(
                    option: themes[i],
                    selected: themes[i].value == c.theme,
                    primary: WebsiteColors.toColor(c.primaryColor),
                    secondary: WebsiteColors.toColor(c.secondaryColor),
                    onTap: () => c.setTheme(themes[i].value),
                  ),
                ),
              ],
            ],
          ),
          if (c.fieldError('theme') case final error?)
            Padding(
              padding: EdgeInsets.only(top: 6.h, left: 4.w),
              child: Text(error, style: TextStyle(fontSize: 12.sp, color: Colors.redAccent)),
            ),
          UIHelper.verticalSpace(16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SettingsColorField(
                  label: 'Primary colour'.tr,
                  value: c.primaryColor,
                  errorText: c.fieldError('primary_color'),
                  onChanged: c.setPrimaryColor,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: SettingsColorField(
                  label: 'Accent colour'.tr,
                  value: c.secondaryColor,
                  errorText: c.fieldError('secondary_color'),
                  onChanged: c.setSecondaryColor,
                ),
              ),
            ],
          ),
        ],
    );
  }
}

/// Contact section: what customers see to reach the shop, and where the
/// banner leads.
class SettingsContactFields extends StatelessWidget {
  const SettingsContactFields({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.read<WebsiteSettingsController>();
    return Column(
        children: [
          SettingsTextField(
            field: 'contact_email',
            label: 'Contact email'.tr,
            controller: c.contactEmail,
            hint: 'shop@example.com',
            keyboard: TextInputType.emailAddress,
            icon: Icons.mail_outline_rounded,
            validator: WebsiteSettingsRules.email,
          ),
          SettingsTextField(
            field: 'contact_phone',
            label: 'Contact phone'.tr,
            controller: c.contactPhone,
            hint: '01XXXXXXXXX',
            keyboard: TextInputType.phone,
            icon: Icons.call_outlined,
            maxLength: 32,
          ),
          SettingsTextField(
            field: 'contact_address',
            label: 'Contact address'.tr,
            controller: c.contactAddress,
            hint: 'Shop or pickup address'.tr,
            maxLength: 500,
            counter: true,
            maxLines: 3,
          ),
          SettingsTextField(
            field: 'banner_link_url',
            label: 'Banner link'.tr,
            controller: c.bannerLink,
            hint: '/products or https://…',
            keyboard: TextInputType.url,
            icon: Icons.link_rounded,
            validator: WebsiteSettingsRules.bannerLink,
            helper: 'Where the banner goes when clicked: a page on your shop (starting with /) or an https:// address. Leave empty for a plain picture.'.tr,
            last: true,
          ),
        ],
    );
  }
}

/// A labelled text field for the settings form. Shows its own check
/// first, then the server's message for [field] from the last save; typing
/// clears the server's message.
class SettingsTextField extends StatelessWidget {
  final String field;
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final bool isRequired;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboard;
  final IconData? icon;
  final String? Function(String value)? validator;
  final bool last;

  /// Shows "used/max" under the field.
  final bool counter;

  const SettingsTextField({
    super.key,
    required this.field,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.isRequired = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboard,
    this.icon,
    this.validator,
    this.last = false,
    this.counter = false,
  });

  String? _validate(BuildContext context, String? value) {
    final text = value ?? '';
    final local = validator?.call(text) ??
        (maxLength == null ? null : WebsiteSettingsRules.maxLength(text, maxLength!));
    if (local != null) return local.trParams({'max': '${maxLength ?? 2048}'});
    return context.read<WebsiteSettingsController>().fieldError(field);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Expanded(child: CustomFieldLabel(label: label, isRequired: isRequired, padding: EdgeInsets.zero)),
                if (!isRequired)
                  Text('Optional'.tr, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: muted)),
              ],
            ),
          ),
          CustomFormField(
            controller: controller,
            hintText: hint,
            hintFontSize: 13.sp,
            inputType: maxLines > 1 ? TextInputType.multiline : keyboard,
            maxline: maxLines,
            textInputAction: maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
            prefixIcon: icon == null ? null : Icon(icon, size: 18.sp, color: muted),
            validator: (value) => _validate(context, value),
            onChanged: (_) => context.read<WebsiteSettingsController>().clearFieldError(field),
          ),
          if (helper != null || counter)
            Padding(
              padding: EdgeInsets.only(top: 6.h, left: 2.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: helper == null
                        ? const SizedBox.shrink()
                        : Text(helper!, style: TextStyle(fontSize: 11.sp, height: 1.35, color: muted)),
                  ),
                  if (counter && maxLength != null) ...[
                    UIHelper.horizontalSpace(8.w),
                    _Counter(controller: controller, max: maxLength!),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "12/160", amber near the limit and red past it.
class _Counter extends StatelessWidget {
  final TextEditingController controller;
  final int max;

  const _Counter({required this.controller, required this.max});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final used = value.text.trim().length;
        final color = used > max
            ? Colors.redAccent
            : (used > max * 0.9 ? warningYellow : AppColorsTheme.textMutedColor(context));
        return Text(
          '$used/$max',
          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: color),
        );
      },
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final WebsiteThemeOption option;
  final bool selected;
  final Color primary;
  final Color secondary;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.option,
    required this.selected,
    required this.primary,
    required this.secondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = selected ? primaryOrange : AppColorsTheme.borderColor(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? primaryOrange.withValues(alpha: 0.07) : AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 10.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: border, width: selected ? 1.6 : 1),
            ),
            child: Column(
              children: [
                _ThemeSketch(theme: option.value, primary: primary, secondary: secondary),
                UIHelper.verticalSpace(8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected) ...[
                      Icon(Icons.check_circle_rounded, size: 14.sp, color: primaryOrange),
                      UIHelper.horizontalSpace(4.w),
                    ],
                    Flexible(
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w800,
                          color: selected ? primaryOrange : AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A tiny wireframe of the theme in the shop's colours: classic (bar,
/// banner, grid), modern (big rounded hero, cards) or minimal (lines).
class _ThemeSketch extends StatelessWidget {
  final String theme;
  final Color primary;
  final Color secondary;

  const _ThemeSketch({required this.theme, required this.primary, required this.secondary});

  @override
  Widget build(BuildContext context) {
    final faint = AppColorsTheme.textMutedColor(context).withValues(alpha: 0.22);
    Widget block(Color color, {double? h, double r = 2, double? w}) => Container(
          height: h,
          width: w,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r)),
        );

    final children = switch (theme) {
      'modern' => [
          block(primary, h: 16, r: 6),
          SizedBox(height: 4),
          Row(children: [
            Expanded(child: block(faint, h: 12, r: 4)),
            SizedBox(width: 3),
            Expanded(child: block(faint, h: 12, r: 4)),
          ]),
          SizedBox(height: 3),
          Align(alignment: Alignment.centerLeft, child: block(secondary, h: 4, w: 18, r: 4)),
        ],
      'minimal' => [
          Row(children: [block(primary, h: 4, w: 14), const Spacer(), block(faint, h: 3, w: 10)]),
          SizedBox(height: 8),
          block(faint, h: 3),
          SizedBox(height: 4),
          block(faint, h: 3),
          SizedBox(height: 4),
          FractionallySizedBox(widthFactor: 0.6, alignment: Alignment.centerLeft, child: block(faint, h: 3)),
          SizedBox(height: 6),
          Align(alignment: Alignment.centerLeft, child: block(secondary, h: 4, w: 14)),
        ],
      _ => [
          block(primary, h: 6),
          SizedBox(height: 3),
          block(secondary.withValues(alpha: 0.75), h: 12),
          SizedBox(height: 3),
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(width: 3),
              Expanded(child: block(faint, h: 11)),
            ],
          ]),
        ],
    };

    // Drawn at a fixed size and scaled to the tile, so it fits any screen.
    return AspectRatio(
      aspectRatio: 72 / 50,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColorsTheme.borderColor(context)),
        ),
        child: FittedBox(
          child: SizedBox(
            width: 72,
            height: 50,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ),
        ),
      ),
    );
  }
}
