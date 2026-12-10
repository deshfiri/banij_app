import 'package:flutter/material.dart';
import '../../../../../constants/image_const.dart';

/// One onboarding slide holding image asset, title key, background color, and hero banner flag.
class OnboardingSlide {
  final String imageAsset;
  final String titleKey;
  final Color backgroundColor;
  final bool isHeroBanner;

  const OnboardingSlide({
    required this.imageAsset,
    required this.titleKey,
    required this.backgroundColor,
    this.isHeroBanner = false,
  });

  static const List<OnboardingSlide> all = [
    OnboardingSlide(
      imageAsset: onboImage,
      titleKey: 'onboarding_slide_1',
      backgroundColor: Color(0xFFF8E9D3),
      isHeroBanner: true,
    ),
    OnboardingSlide(
      imageAsset: onboImage2,
      titleKey: 'onboarding_slide_2',
      backgroundColor: Color(0xFFF8E9D3),
      isHeroBanner: true,
    ),
    OnboardingSlide(
      imageAsset: onboImage3,
      titleKey: 'onboarding_slide_3',
      backgroundColor: Color(0xFFF8E9D3),
      isHeroBanner: true,
    ),
  ];
}
