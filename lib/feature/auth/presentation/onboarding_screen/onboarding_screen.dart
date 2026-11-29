import 'dart:async';
import 'dart:math' as math;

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

/// Intro carousel: short hero gradient behind the white logo and the
/// theme/language toggles, auto-sliding poster cards that float over the
/// hero's curved edge (neighbours peek in at the sides), and a gradient
/// "Get Started" button.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Duration _autoSlideInterval = Duration(milliseconds: 4500);
  static const Duration _slideDuration = Duration(milliseconds: 600);
  static const List<OnboardingSlide> _slides = OnboardingSlide.all;

  /// Below 1 so the previous/next posters peek in at the screen edges.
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
    // The posters are large PNGs; decode them up front so an auto-slide
    // never lands on a blank card while the next image loads.
    if (_postersPrecached) return;
    _postersPrecached = true;
    for (final slide in _slides) {
      precacheImage(AssetImage(slide.imageAsset), context);
    }
  }

  /// (Re)starts auto-sliding, so a manual swipe gets a full interval
  /// before the next automatic move.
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

  /// Width at which the portrait layout switches to the tablet layout.
  static const double _tabletWidth = 600;

  /// Hero height (design units, `.h`-scaled by [AuthScaffold]) for the
  /// current screen: a band behind the top bar in landscape, shorter on
  /// tablets so it does not take a third of the screen.
  double _heroHeight(Size size) {
    if (size.width > size.height) return 64;
    return size.shortestSide >= _tabletWidth ? 170 : 210;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    return AuthScaffold(
      // Portrait: a tall hero the posters overlap. Landscape: just a band
      // behind the top bar, so the posters keep the height.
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
      // A finger drag (not the timer) restarts the auto-slide clock.
      onNotification: (notification) {
        if (notification.dragDetails != null) _startAutoSlide();
        return false;
      },
      child: PageView.builder(
        controller: _pageController,
        itemCount: _slides.length,
        onPageChanged: (index) => setState(() => _currentPage = index),
        itemBuilder: (_, index) => _CarouselPage(
          controller: _pageController,
          index: index,
          child: OnboardingSlideView(slide: _slides[index], maxWidth: maxPosterWidth),
        ),
      ),
    );
  }

  Widget _indicator() =>
      OnboardingPageIndicator(count: _slides.length, current: _currentPage, onTap: _goToPage);

  /// Phones and tablets upright: posters overlapping the hero, then the
  /// dots and the actions. Tablets also get the headline and a capped
  /// poster size so nothing grows oversized.
  Widget _buildPortrait(BoxConstraints constraints) {
    final isTablet = constraints.maxWidth >= _tabletWidth;
    // The hero ends (heroHeight − top bar) below the top of the body; start
    // the posters ~46 units above that so they overlap its curved edge by
    // the same amount on every screen. The top bar is 64 design units.
    final heroHeight = _heroHeight(MediaQuery.sizeOf(context));
    final topGap = ((heroHeight - 64 - 46).h).clamp(16.0, 200.0);

    if (!isTablet) {
      return Column(
        children: [
          SizedBox(height: topGap),
          Expanded(child: _carousel(maxPosterWidth: 500)),
          const SizedBox(height: 6),
          _indicator(),
          _OnboardingActions(onGetStarted: _navigateToLogin, onSkip: _navigateToLogin),
        ],
      );
    }

    // Tablet: the poster takes the height left after the dots, headline and
    // actions (~290), capped so it never grows oversized; those follow it
    // directly — no stretched gap.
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
          const _Headline(center: true),
          _OnboardingActions(onGetStarted: _navigateToLogin, onSkip: _navigateToLogin),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Phones sideways: posters on the left, headline, dots and actions on
  /// the right, so neither has to shrink to fit the short height.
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
                    const _Headline(center: false),
                    const SizedBox(height: 14),
                    _indicator(),
                    _OnboardingActions(onGetStarted: _navigateToLogin, onSkip: _navigateToLogin, compact: true),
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

/// "Bring your products closer to opportunity." with its subtitle; shown
/// where there is room for it (tablets, landscape).
class _Headline extends StatelessWidget {
  final bool center;

  const _Headline({required this.center});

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

/// Carousel effect: the peeking side cards are smaller and faded, growing
/// to full size and opacity as they slide into the centre.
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
          opacity: 1 - distance * 0.5,
          child: Transform.scale(scale: 1 - distance * 0.1, child: child),
        );
      },
    );
  }
}

/// "GET STARTED" gradient button and "SKIP" text link. Sizes are fixed
/// logical pixels (not screen-scaled) so the button looks the same on a
/// small phone, a tablet and in landscape.
class _OnboardingActions extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onSkip;

  /// Landscape: no side padding (the column already has it), smaller gaps.
  final bool compact;

  const _OnboardingActions({required this.onGetStarted, required this.onSkip, this.compact = false});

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
