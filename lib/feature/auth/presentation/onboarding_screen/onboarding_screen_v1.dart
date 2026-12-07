import 'dart:async';
import 'dart:math' as math;

import 'package:bbnij/helpers/ui_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/gradient_button.dart';
import '../../../../constants/color.dart';
import '../login_screen/loginScreen.dart';
import '../widgets/auth_scaffold.dart';
import 'widgets/onboarding_page_indicator.dart';
import 'widgets/onboarding_slide.dart';
import 'widgets/onboarding_slide_view.dart';
import 'widgets/wave_reveal_route.dart';

/// Backup Version 1 Onboarding Screen.
class OnboardingScreenV1 extends StatefulWidget {
  const OnboardingScreenV1({super.key});

  @override
  State<OnboardingScreenV1> createState() => _OnboardingScreenV1State();
}

class _OnboardingScreenV1State extends State<OnboardingScreenV1> {
  static const Duration _autoSlideInterval = Duration(milliseconds: 4500);
  static const Duration _slideDuration = Duration(milliseconds: 600);
  static const List<OnboardingSlide> _slides = OnboardingSlide.all;

  static const double _viewportFraction = 0.88;

  late final PageController _pageController;
  Timer? _autoSlideTimer;
  int _currentPage = 0;
  bool _postersPrecached = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: _viewportFraction);
    _startAutoSlide();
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

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(_autoSlideInterval, (_) {
      if (!_pageController.hasClients) return;
      _pageController.animateToPage(
        (_currentPage + 1) % _slides.length,
        duration: _slideDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _goToPage(int index) {
    _pageController.animateToPage(index, duration: _slideDuration, curve: Curves.easeInOutCubic);
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(context, WaveRevealRoute(page: const LoginScreen()));
  }

  static const double _tabletWidth = 600;

  double _heroHeight(Size size) {
    if (size.width > size.height) return 64;
    return size.shortestSide >= _tabletWidth ? 170 : 210;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    return AuthScaffold(
      heroHeight: _heroHeight(size),
      showToggleSnackBars: true,
      body: LayoutBuilder(
        builder: (context, constraints) =>
            isLandscape ? _buildLandscape(constraints) : _buildPortrait(constraints),
      ),
    );
  }

  Widget _carousel({required double maxPosterWidth}) {
    return NotificationListener<ScrollStartNotification>(
      onNotification: (notification) {
        if (notification.dragDetails != null) _startAutoSlide();
        return false;
      },
      child: PageView.builder(
        controller: _pageController,
        itemCount: _slides.length,
        onPageChanged: (index) => setState(() => _currentPage = index),
        itemBuilder: (_, index) => _CarouselPageV1(
          controller: _pageController,
          index: index,
          child: OnboardingSlideView(slide: _slides[index], maxWidth: maxPosterWidth),
        ),
      ),
    );
  }

  Widget _indicator() =>
      OnboardingPageIndicator(count: _slides.length, current: _currentPage, onTap: _goToPage);

  Widget _buildPortrait(BoxConstraints constraints) {
    final isTablet = constraints.maxWidth >= _tabletWidth;
    final heroHeight = _heroHeight(MediaQuery.sizeOf(context));
    final topGap = ((heroHeight - 64 - 46).h).clamp(16.0, 200.0);

    if (!isTablet) {
      return Column(
        children: [

          // UIHelper.verticalSpace(20.h),
          SizedBox(height: topGap),
          Expanded(child: _carousel(maxPosterWidth: 500)),
          UIHelper.verticalSpace(6.h),
          // const SizedBox(height: 6),
          _indicator(),
          _OnboardingActionsV1(onGetStarted: _navigateToLogin, onSkip: _navigateToLogin),
        ],
      );
    }

    final posterWidth = math.min(520.0, constraints.maxWidth * 0.65);
    final carouselHeight = math.max(
      200.0,
      math.min(
        posterWidth / OnboardingSlideView.posterAspectRatio + 24,
        constraints.maxHeight - topGap - 290,
      ),
    );
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: topGap),
          SizedBox(height: carouselHeight, child: _carousel(maxPosterWidth: posterWidth)),
          const SizedBox(height: 14),
          _indicator(),
          const SizedBox(height: 14),
          const _HeadlineV1(center: true),
          _OnboardingActionsV1(onGetStarted: _navigateToLogin, onSkip: _navigateToLogin),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLandscape(BoxConstraints constraints) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 24, 8),
      child: Row(
        children: [
          Expanded(flex: 11, child: _carousel(maxPosterWidth: 500)),
          const SizedBox(width: 16),
          Expanded(
            flex: 10,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _HeadlineV1(center: false),
                    const SizedBox(height: 14),
                    _indicator(),
                    _OnboardingActionsV1(onGetStarted: _navigateToLogin, onSkip: _navigateToLogin, compact: true),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadlineV1 extends StatelessWidget {
  final bool center;

  const _HeadlineV1({required this.center});

  @override
  Widget build(BuildContext context) {
    final align = center ? TextAlign.center : TextAlign.start;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            'onboarding_title'.tr,
            textAlign: align,
            style: TextStyle(
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'onboarding_subtitle'.tr,
            textAlign: align,
            style: TextStyle(fontSize: 13, height: 1.45, color: AppColorsTheme.textMutedColor(context)),
          ),
        ],
      ),
    );
  }
}

class _CarouselPageV1 extends StatelessWidget {
  final PageController controller;
  final int index;
  final Widget child;

  const _CarouselPageV1({required this.controller, required this.index, required this.child});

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
          opacity: 1 - distance * 0.5,
          child: Transform.scale(scale: 1 - distance * 0.1, child: child),
        );
      },
    );
  }
}

class _OnboardingActionsV1 extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onSkip;
  final bool compact;

  const _OnboardingActionsV1({required this.onGetStarted, required this.onSkip, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: compact ? const EdgeInsets.only(top: 14) : const EdgeInsets.fromLTRB(24, 12, 24, 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GradientButton(
              label: 'get_started'.tr.toUpperCase(),
              trailingIcon: Icons.arrow_forward_rounded,
              height: compact ? 48 : 54,
              fontSize: compact ? 14 : 15,
              onPressed: onGetStarted,
            ),
            SizedBox(height: compact ? 2 : 4),
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppColorsTheme.textMutedColor(context),
                minimumSize: const Size(88, 40),
              ),
              child: Text(
                'skip'.tr.toUpperCase(),
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
