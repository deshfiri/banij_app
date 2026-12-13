import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../helpers/di.dart';
import '../../../../providers/theme_provider.dart';

/// Theme and language switches for the sign-in screens' header, styled as
/// the dashboard's rounded-square hero buttons.
///
/// The language is saved as `isBengali` and applied with
/// `Get.updateLocale`, which rebuilds the app, so the label is read fresh
/// on every build.
class AuthHeroToggles extends StatelessWidget {
  const AuthHeroToggles({super.key});

  static bool get _isBengali => appData.read('isBengali') ?? false;

  Future<void> _toggleLanguage() async {
    final toBengali = !_isBengali;
    await appData.write('isBengali', toBengali);
    Get.updateLocale(toBengali ? const Locale('bn', 'BD') : const Locale('en', 'US'));
  }

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeroIconButton(
          icon: isDark ? Icons.wb_sunny_rounded : Icons.dark_mode_outlined,
          tooltip: 'dark_mode'.tr,
          square: true,
          onTap: () => context.read<ThemeProvider>().toggleDarkMode(!isDark),
        ),
        SizedBox(width: 8 * scale),
        _HeroLanguageButton(label: _isBengali ? 'বাংলা' : 'EN', onTap: _toggleLanguage),
      ],
    );
  }
}

/// Rounded-square hero button with the translate icon and the current
/// language, matching [HeroIconButton]'s square style.
class _HeroLanguageButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HeroLanguageButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12 * scale),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
    );

    final button = Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: SizedBox(
          height: 40 * scale,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10 * scale),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.g_translate_rounded, color: Colors.white, size: 16 * scale),
                SizedBox(width: 5 * scale),
                Text(
                  label,
                  style: TextStyle(fontSize: 11.5 * scale, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Tooltip(message: 'change_language'.tr, child: button);
  }
}
