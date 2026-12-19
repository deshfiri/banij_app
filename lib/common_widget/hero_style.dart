import 'package:flutter/material.dart';

import '../constants/color.dart';

/// The header look shared by every screen, partner and supplier alike: the
/// partner dashboard's deep orange (warm ember in dark mode), rounded-square
/// buttons, the logo beside the first button and the page sheet's rounded
/// top under the header.
class HeroStyle {
  HeroStyle._();

  /// Header (and other brand-panel) gradient.
  static List<Color> gradient(BuildContext context) => AppColorsTheme.homeHeroGradient(context);
}
