import 'package:flutter/material.dart';

/// Centers content and limits it to [maxWidth] on tablets.
class AddressContentFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const AddressContentFrame({super.key, required this.child, this.maxWidth = 720});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}
