import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import 'auth_hero_toggles.dart';

/// Shared frame for the sign-in screens, in the partner dashboard's pattern:
/// the standard [HeroPageHeader] (deep orange, logo, rounded-square buttons,
/// the page sheet's rounded top below) with the theme and language switches
/// on the right, then the screen [body] on the white page.
///
/// The sign-in screens always use the partner look, whatever role was last
/// signed in on the device.
class AuthScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Small widget beside the title (e.g. a step pill).
  final Widget? badge;
  final Widget body;
  final Widget? bottomNavigationBar;

  /// Back button action; null hides the button (the sign-in screen).
  final VoidCallback? onBack;
  final bool showToggles;

  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    required this.body,
    this.bottomNavigationBar,
    this.onBack,
    this.showToggles = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context, partner: true),
        bottomNavigationBar: bottomNavigationBar,
        body: Column(
          children: [
            HeroPageHeader(
              title: title,
              subtitle: subtitle,
              badge: badge,
              partnerStyle: true,
              showLeading: onBack != null,
              onBack: onBack,
              trailing: showToggles ? const AuthHeroToggles() : null,
            ),
            Expanded(child: SafeArea(top: false, child: body)),
          ],
        ),
      ),
    );
  }
}

/// Standard scrolling body for [AuthScaffold] content: the partner screens'
/// padding, and a 720 column centred on tablets (in line with the header).
///
/// With a [footer], the body fills the screen: [children] at the top and
/// the footer at the bottom, so tall phones get no empty strip under the
/// content. When it doesn't all fit (small phones, the keyboard open) the
/// footer simply follows the content and everything scrolls.
class AuthScrollBody extends StatelessWidget {
  final List<Widget> children;
  final Widget? footer;

  const AuthScrollBody({super.key, required this.children, this.footer});

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(16.w, 18.h, 16.w, footer == null ? 24.h : 16.h);
    final content = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        // Scrolling the form also closes the keyboard.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: padding,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 720,
              minHeight: footer == null ? 0 : (constraints.maxHeight - padding.vertical).clamp(0.0, double.infinity),
            ),
            child: footer == null
                ? content
                // spaceBetween hands the spare height to the gap above the
                // footer; with none spare the two just stack.
                : Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [content, Padding(padding: EdgeInsets.only(top: 24.h), child: footer)],
                  ),
          ),
        ),
      ),
    );
  }
}
