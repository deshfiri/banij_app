import 'package:flutter/material.dart';

/// Closes the keyboard when the user taps an empty part of the screen.
///
/// Wraps every route (from the app builder). Taps that something else
/// handles — another text field, a button, a link — still go to it: this
/// only acts when no widget below claims the tap, so moving between fields
/// never flickers the keyboard.
class KeyboardDismissOnTap extends StatelessWidget {
  final Widget child;

  const KeyboardDismissOnTap({super.key, required this.child});

  /// Unfocuses the field that has the keyboard, if any.
  static void dismiss() {
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (focus == null || context == null) return;
    // Only text input: the focus node sits on (or just inside) EditableText.
    final isTextField = context.widget is EditableText || context.findAncestorWidgetOfExactType<EditableText>() != null;
    if (isTextField) focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: dismiss,
      child: child,
    );
  }
}
