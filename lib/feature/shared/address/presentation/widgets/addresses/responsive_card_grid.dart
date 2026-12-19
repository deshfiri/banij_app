import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Lays out [children] in one column on phones and two on wide screens.
class ResponsiveCardGrid extends StatelessWidget {
  final List<Widget> children;
  final double wideBreakpoint;

  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.wideBreakpoint = 640,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= wideBreakpoint ? 2 : 1;
        final spacing = 14.w;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: 14.h,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
