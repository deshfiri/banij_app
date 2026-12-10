import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color.dart';

/// Full-width primary button with smooth animated gradient color transitions.
class AnimatedGradientButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;
  final double? height;
  final bool isLoading;
  final double? fontSize;

  const AnimatedGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.height,
    this.isLoading = false,
    this.fontSize,
  });

  @override
  State<AnimatedGradientButton> createState() => _AnimatedGradientButtonState();
}

class _AnimatedGradientButtonState extends State<AnimatedGradientButton>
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
          height: (widget.height ?? 54).h,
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
              onTap: widget.isLoading ? null : widget.onPressed,
              borderRadius: radius,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: widget.isLoading
                      ? [
                          SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5.w,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ]
                      : [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.label,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: (widget.fontSize ?? 15).sp,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          if (widget.trailingIcon != null) ...[
                            SizedBox(width: 8.w),
                            Icon(widget.trailingIcon, color: Colors.white, size: widget.fontSize == null ? 18.sp : widget.fontSize! * 1.2),
                          ],
                        ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
