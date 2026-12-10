import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/di.dart';
import '../../../../helpers/ui_helpers.dart';
import '../login_screen/loginScreen.dart';
import 'widgets/onboarding_page_indicator.dart';
import 'widgets/onboarding_slide.dart';
import 'widgets/onboarding_slide_view.dart';
import 'widgets/wave_reveal_route.dart';

/// Onboarding Screen with manual Carousel Slider (`PageView`), dot indicators (No auto-slide),
/// and top Language Toggle & Skip buttons:
/// Cream background (`#F8E9D3`), top language toggle & Skip, card poster slides, slide titles, and animated gradient button.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<OnboardingSlide> _slides = OnboardingSlide.all;
  static const String _seenKey = 'seen_onboarding';
  static const double _viewportFraction = 0.88;

  late final PageController _pageController;
  int _currentPage = 0;
  bool _postersPrecached = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: _viewportFraction);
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
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? darkBackground : slide.backgroundColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar with Language Toggle and Skip Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _LanguageToggle(),
                    TextButton(
                      onPressed: _navigateToLogin,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColorsTheme.textMainColor(context),
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'skip'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Carousel Slider (PageView - Manual Swipe Only)
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (_, index) => _CarouselPage(
                    controller: _pageController,
                    index: index,
                    child: OnboardingSlideView(slide: _slides[index], maxWidth: 520),
                  ),
                ),
              ),
              UIHelper.verticalSpace(12.h),
              // Headline Title
              _Headline(slide: slide),
              UIHelper.verticalSpace(16.h),
              // Pagination Indicators (Dots)
              OnboardingPageIndicator(
                count: _slides.length,
                current: _currentPage,
                onTap: _goToPage,
              ),
              UIHelper.verticalSpace(20.h),
              // Continue / Get Started Animated Action Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _AnimatedGradientButton(
                    label: (_currentPage == _slides.length - 1 ? 'get_started'.tr : 'continue'.tr).toUpperCase(),
                    height: 52,
                    fontSize: 15,
                    onPressed: _handleContinue,
                  ),
                ),
              ),
              UIHelper.verticalSpace(24.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatefulWidget {
  const _LanguageToggle();

  @override
  State<_LanguageToggle> createState() => _LanguageToggleState();
}

class _LanguageToggleState extends State<_LanguageToggle> {
  late bool _isBengali = appData.read('isBengali') ?? (Get.locale?.languageCode == 'bn');

  Future<void> _toggle() async {
    final newIsBengali = !_isBengali;
    await appData.write('isBengali', newIsBengali);
    if (!mounted) return;
    setState(() => _isBengali = newIsBengali);
    Get.updateLocale(newIsBengali ? const Locale('bn', 'BD') : const Locale('en', 'US'));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: primaryOrange.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language_rounded, size: 15.sp, color: primaryOrange),
            SizedBox(width: 4.w),
            Text(
              _isBengali ? 'বাংলা' : 'ENG',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w800,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedGradientButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final double height;
  final double fontSize;

  const _AnimatedGradientButton({
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.fontSize = 15,
  });

  @override
  State<_AnimatedGradientButton> createState() => _AnimatedGradientButtonState();
}

class _AnimatedGradientButtonState extends State<_AnimatedGradientButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  late final Animation<Color?> _colorAnimation1 = ColorTween(
    begin: primaryOrange,
    end: const Color(0xFFE50914),
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  late final Animation<Color?> _colorAnimation2 = ColorTween(
    begin: secondaryOrange,
    end: const Color(0xFFF59E0B),
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28.r);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: widget.height.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _colorAnimation1.value ?? primaryOrange,
                _colorAnimation2.value ?? secondaryOrange,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: (_colorAnimation1.value ?? primaryOrange).withValues(alpha: 0.4),
                blurRadius: 18.r,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: radius,
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: widget.fontSize.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Headline extends StatelessWidget {
  final OnboardingSlide slide;

  const _Headline({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Text(
          slide.titleKey.tr,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 20.sp,
            height: 1.3,
            fontWeight: FontWeight.w900,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
      ),
    );
  }
}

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
