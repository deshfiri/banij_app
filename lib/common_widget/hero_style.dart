import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../constants/color.dart';
import '../helpers/di.dart';

/// Which header look a screen gets, by the signed-in role.
///
/// Partner screens follow the partner dashboard: deep orange, rounded-square
/// buttons, the logo beside the first button and the page sheet's rounded
/// top under the header. Supplier screens keep the classic header: lighter
/// orange, round buttons, the logo centred and a rounded header bottom.
class HeroStyle {
  HeroStyle._();

  /// Read each time a header builds; the role is saved at sign-in.
  static bool get partner => appData.read(kKeyIsSupplier) != true;

  /// Header (and other brand-panel) gradient for the current role.
  static List<Color> gradient(BuildContext context) =>
      partner ? AppColorsTheme.homeHeroGradient(context) : AppColorsTheme.heroGradient(context);
}
