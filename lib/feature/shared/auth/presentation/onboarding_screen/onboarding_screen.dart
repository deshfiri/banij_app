import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/di.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../login_screen/loginScreen.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';
import 'widgets/onboarding_page_indicator.dart';
import 'widgets/onboarding_slide.dart';
import 'widgets/onboarding_slide_view.dart';
import 'widgets/wave_reveal_route.dart';

/// Onboarding, in the sign-in screens' frame ([AuthScaffold]): the orange
/// header with the logo, theme and language switches;
/// then an auto-sliding illustration (every 4 seconds), two-tone headline and
/// description, page dots, and Continue + Skip link at the bottom.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<OnboardingSlide> _slides = OnboardingSlide.all;
  static const String _seenKey = 'seen_onboarding';

  /// Width cap for the content on tablets.
  static const double _maxContentWidth = 520;

  late final PageController _pageController;
  int _currentPage = 0;
  bool _postersPrecached = false;
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % _slides.length;
      _goToPage(next);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_postersPrecached) return;
    _postersPrecached = true;
    for (final slide in _slides) {
      precacheImage(AssetImage(slide.imageAsset), context);
    }
  }

  void _goToPage(int index) {
    _startAutoSlide(); // Reset timer on manual navigation
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    appData.write(_seenKey, true);
    Navigator.pushReplacement(context, WaveRevealRoute(page: const LoginScreen()));
  }

  void _handleContinue() {
    if (_currentPage < _slides.length - 1) {
      _goToPage(_currentPage + 1);
    } else {
      _navigateToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    final isLast = _currentPage == _slides.length - 1;

    return AuthScaffold(
      title: 'onboarding_welcome'.tr,
      subtitle: 'onboarding_title'.tr,
      badge: null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(
            children: [
              UIHelper.verticalSpace(8.h),
              // Swipeable / Auto-sliding illustrations.
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (_, index) => _CarouselPage(
                    controller: _pageController,
                    index: index,
                    child: OnboardingSlideView(slide: _slides[index], maxWidth: _maxContentWidth),
                  ),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              _SlideText(slide: slide),
              UIHelper.verticalSpace(14.h),
              OnboardingPageIndicator(count: _slides.length, current: _currentPage, onTap: _goToPage),
              UIHelper.verticalSpace(14.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthPrimaryButton(
                      label: (isLast ? 'get_started' : 'continue').tr,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: _handleContinue,
                    ),
                    if (!isLast) ...[
                      UIHelper.verticalSpace(10.h),
                      Center(
                        child: TextButton(
                          onPressed: _navigateToLogin,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColorsTheme.textMutedColor(context),
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          ),
                          child: Text(
                            'skip'.tr,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorsTheme.textMutedColor(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              UIHelper.verticalSpace(16.h),
            ],
          ),
        ),
      ),
    );
  }
}

/// The slide's headline and description, cross-faded when the slide
/// changes. The block keeps a fixed height (two headline lines, three
/// description lines), so the illustration above never jumps.
class _SlideText extends StatelessWidget {
  final OnboardingSlide slide;

  const _SlideText({required this.slide});

  static const double _titleHeight = 1.3;
  static const double _bodyHeight = 1.5;

  @override
  Widget build(BuildContext context) {
    final titleSize = math.min(22.sp, 28.0);
    final bodySize = math.min(13.sp, 16.0);
    final gap = 8.h;

    final fullTitle = slide.titleKey.tr;
    final parts = fullTitle.contains(',') ? fullTitle.split(',') : [fullTitle, ''];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: SizedBox(
        height: titleSize * _titleHeight * 2 + gap + bodySize * _bodyHeight * 3 + 4.h,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: Column(
            key: ValueKey(slide.titleKey),
            children: [
              RichText(
                textAlign: TextAlign.center,
                maxLines: 2,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: titleSize,
                    height: _titleHeight,
                    fontWeight: FontWeight.w900,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                  ),
                  children: [
                    TextSpan(
                      text: '${parts[0]}${parts.length > 1 ? ',' : ''}\n',
                      style: TextStyle(color: AppColorsTheme.textMainColor(context)),
                    ),
                    if (parts.length > 1)
                      TextSpan(
                        text: parts.skip(1).join(',').trim(),
                        style: const TextStyle(color: primaryOrange),
                      ),
                  ],
                ),
              ),
              SizedBox(height: gap),
              Text(
                slide.subtitleKey.tr,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: bodySize,
                  height: _bodyHeight,
                  fontWeight: FontWeight.w400,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fades and slightly shrinks an illustration as it slides away.
class _CarouselPage extends StatelessWidget {
  final PageController controller;
  final int index;
  final Widget child;

  const _CarouselPage({required this.controller, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        double page = index.toDouble();
        if (controller.hasClients && controller.position.haveDimensions) {
          page = controller.page ?? page;
        }
        final distance = (page - index).abs().clamp(0.0, 1.0);
        return Opacity(
          opacity: 1 - distance * 0.4,
          child: Transform.scale(scale: 1 - distance * 0.08, child: child),
        );
      },
    );
  }
}
