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

  /// The three onboarding steps, in order: products → e-commerce → payment.
  /// The illustrations are drawn for a white page, so every step uses white.
  static const List<OnboardingSlide> all = [
    OnboardingSlide(
      imageAsset: onboProductsImage,
      titleKey: 'onboarding_slide_1',
      backgroundColor: Colors.white,
      isHeroBanner: true,
    ),
    OnboardingSlide(
      imageAsset: onboEcommerceImage,
      titleKey: 'onboarding_slide_2',
      backgroundColor: Colors.white,
      isHeroBanner: true,
    ),
    OnboardingSlide(
      imageAsset: onboPaymentImage,
      titleKey: 'onboarding_slide_3',
      backgroundColor: Colors.white,
      isHeroBanner: true,
    ),
  ];
}
