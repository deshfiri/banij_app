import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../model/website_settings_models.dart';

/// State of the colour sheet: the colour chosen (lowercase `#rrggbb`), the
/// hex field (without `#`) and the error under it.
class SettingsColorController extends ChangeNotifier {
  String selected;
  final TextEditingController hex;
  String? error;

  bool _disposed = false;

  /// Starts on [initial], or the default primary when it is not a hex colour.
  SettingsColorController(String initial) : this._(WebsiteColors.normalise(initial) ?? WebsiteColors.defaultPrimary);

  SettingsColorController._(this.selected) : hex = TextEditingController(text: selected.substring(1));

  static String get _invalid => 'Use six hex digits, for example 1f2937.'.tr;

  /// A palette colour: selected and written into the field.
  void choose(String value) {
    selected = value;
    error = null;
    hex.text = value.substring(1);
    _notify();
  }

  /// The field changed: a valid hex is selected; six characters that are
  /// not one show the error.
  void typed(String text) {
    final value = WebsiteColors.normalise(text);
    if (value != null) selected = value;
    error = text.length == 6 && value == null ? _invalid : null;
    _notify();
  }

  /// The colour to return: the field as lowercase `#rrggbb`, or null (with
  /// [error] shown) when it is not six hex digits.
  String? apply() {
    final value = WebsiteColors.normalise(hex.text);
    if (value == null) {
      error = _invalid;
      _notify();
    }
    return value;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    hex.dispose();
    super.dispose();
  }
}
