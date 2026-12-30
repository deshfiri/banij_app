import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import 'onboarding_slide.dart';

/// One onboarding slide: a full illustration (hero banner) or a poster card.
class OnboardingSlideView extends StatelessWidget {
  static const double posterAspectRatio = 1080 / 1400;

  final OnboardingSlide slide;
  final double maxWidth;

  const OnboardingSlideView({super.key, required this.slide, this.maxWidth = 600});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (slide.isHeroBanner) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Organic backdrop blob shape with ambient glow
                Container(
                  width: 260.w,
                  height: 260.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF5ECE1).withValues(alpha: isDark ? 0.12 : 0.08),
                    boxShadow: [
                      BoxShadow(
                        color: primaryOrange.withValues(alpha: isDark ? 0.35 : 0.15),
                        blurRadius: 70,
                        spreadRadius: 15,
                      ),
                    ],
                  ),
                ),
                SizedBox.expand(
                  child: Image.asset(
                    slide.imageAsset,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => Center(
                      child: Icon(Icons.image_not_supported_rounded, size: 56.sp, color: primaryOrange),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 7.h, vertical: 12.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: AspectRatio(
            aspectRatio: posterAspectRatio,
            child: _PosterCard(imageAsset: slide.imageAsset),
          ),
        ),
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  final String imageAsset;

  const _PosterCard({required this.imageAsset});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(26.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.2 : 0.22),
            blurRadius: 32,
            spreadRadius: isDark ? 1 : 0,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Transparent color blend overlay matching background color (#F8E9D3)
            ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFF8E9D3).withValues(alpha: 0.08),
                    Colors.transparent,
                    const Color(0xFFF8E9D3).withValues(alpha: 0.18),
                  ],
                ).createShader(bounds);
              },
              blendMode: BlendMode.multiply,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: AppColorsTheme.cardBg(context),
                  child: Center(
                    child: Icon(Icons.image_not_supported_rounded, size: 56.sp, color: primaryOrange),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
