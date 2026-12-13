import 'package:flutter/material.dart';

import '../constants/color.dart';

/// The app's round orange "+" button for starting something new (a top-up,
/// a withdrawal request, a payout method, a website, an address...). Give it
/// to a Scaffold's `floatingActionButton`, so it sits at the bottom right.
///
/// Lists under it should end with [scrollClearance] of padding, so their
/// last item can scroll clear of the button.
class CircularAddButton extends StatelessWidget {
  /// Tooltip and screen-reader label, already translated.
  final String tooltip;

  /// Null makes the button inert (e.g. while saving).
  final VoidCallback? onPressed;
  final IconData icon;

  const CircularAddButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });

  /// Bottom padding for a scrolling list under the button: its 56 height,
  /// the 16 margin below it, and a little air.
  static const double scrollClearance = 88;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      shape: const CircleBorder(),
      backgroundColor: primaryOrange,
      foregroundColor: Colors.white,
      elevation: 4,
      child: Semantics(
        label: tooltip,
        button: true,
        enabled: onPressed != null,
        child: Icon(icon, size: 26),
      ),
    );
  }
}
