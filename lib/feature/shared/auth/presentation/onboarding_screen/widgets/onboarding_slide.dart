import '../../../../../../constants/image_const.dart';

/// One onboarding slide: illustration, headline key, description key, and
/// whether the illustration is drawn as a full hero banner.
class OnboardingSlide {
  final String imageAsset;
  final String titleKey;
  final String subtitleKey;
  final bool isHeroBanner;

  const OnboardingSlide({
    required this.imageAsset,
    required this.titleKey,
    required this.subtitleKey,
    this.isHeroBanner = false,
  });

  /// The three onboarding steps, in order: products → e-commerce → payment.
  static const List<OnboardingSlide> all = [
    OnboardingSlide(
      imageAsset: onboProductsImage,
      titleKey: 'onboarding_slide_1',
      subtitleKey: 'onboarding_subtitle_1',
      isHeroBanner: true,
    ),
    OnboardingSlide(
      imageAsset: onboEcommerceImage,
      titleKey: 'onboarding_slide_2',
      subtitleKey: 'onboarding_subtitle_2',
      isHeroBanner: true,
    ),
    OnboardingSlide(
      imageAsset: onboPaymentImage,
      titleKey: 'onboarding_slide_3',
      subtitleKey: 'onboarding_subtitle_3',
      isHeroBanner: true,
    ),
  ];
}
