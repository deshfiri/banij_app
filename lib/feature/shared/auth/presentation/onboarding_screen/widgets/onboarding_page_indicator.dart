import 'package:flutter/material.dart';

import '../../../../../../constants/color.dart';

/// Capsule indicator: the active page stretches into a pill in the
/// dashboard hero's orange gradient.
/// Dots are tappable (with a comfortable touch area) when [onTap] is set.
/// Fixed sizes, so the dots look the same on phones, tablets and landscape.
class OnboardingPageIndicator extends StatelessWidget {
  final int count;
  final int current;
  final ValueChanged<int>? onTap;

  const OnboardingPageIndicator({super.key, required this.count, required this.current, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isActive = index == current;
        final dot = AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: isActive ? 26 : 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: isActive ? const LinearGradient(colors: [heroHomeStart, heroHomeEnd]) : null,
            color: isActive ? null : (isDark ? const Color(0xFF334155) : primaryOrange.withValues(alpha: 0.2)),
          ),
        );
        if (onTap == null) return dot;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap!(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: dot,
          ),
        );
      }),
    );
  }
}
