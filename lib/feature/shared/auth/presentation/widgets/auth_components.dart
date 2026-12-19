import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';

/// "Already have an account? Sign in" style prompt with an orange action.
class AuthLinkPrompt extends StatelessWidget {
  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  const AuthLinkPrompt({super.key, required this.prompt, required this.actionLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          prompt,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: AppColorsTheme.textMutedColor(context)),
        ),
        UIHelper.horizontalSpace(4.w),
        GestureDetector(
          onTap: onTap,
          child: Text(
            actionLabel,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900, color: primaryOrange),
          ),
        ),
      ],
    );
  }
}

/// Orange link with a leading icon, e.g. "‹ Back to sign in".
class AuthTextLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  const AuthTextLink({super.key, required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: primaryOrange),
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 16.sp),
        label: Text(label, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

/// Main action of a sign-in form, in the dashboard forms' button style: a
/// steady brand gradient, 14 corners, a soft orange shadow and a white label
/// with an optional trailing icon. Shows a spinner (and ignores taps) while
/// [isLoading].
class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;
  final bool isLoading;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(color: primaryOrange.withValues(alpha: 0.3), blurRadius: 12.r, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: radius,
          child: SizedBox(
            height: 50.h,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4.w,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (trailingIcon != null) ...[
                          UIHelper.horizontalSpace(8.w),
                          Icon(trailingIcon, size: 18.sp, color: Colors.white),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary (outlined) button that pairs with [GradientButton].
class AuthOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Corner radius; the default is a pill.
  final double radius;

  const AuthOutlinedButton({super.key, required this.label, required this.onPressed, this.icon, this.radius = 28});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(this.radius.r);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: Ink(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: isDark ? AppColorsTheme.innerCardBg(context) : lightBackground,
            borderRadius: radius,
            border: Border.all(color: isDark ? darkCardBorderColor : primaryOrange.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16.sp, color: AppColorsTheme.textMainColor(context)),
                UIHelper.horizontalSpace(6.w),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tinted icon tile + title (+ optional subtitle): the dashboard's form
/// section heading, used at the top of an [AuthSectionCard].
class AuthSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const AuthSectionHeader({super.key, required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, color: primaryOrange, size: 18.sp),
        ),
        UIHelper.horizontalSpace(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                UIHelper.verticalSpace(2.h),
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Numbered step progress (1 — 2 — 3). Completed steps turn green with a
/// check, the active one is an orange gradient circle.
class AuthStepIndicator extends StatelessWidget {
  final List<String> titles;
  final int currentStep;

  const AuthStepIndicator({super.key, required this.titles, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final border = AppColorsTheme.borderColor(context);

    return Row(
      children: List.generate(titles.length, (index) {
        final stepNum = index + 1;
        final isCompleted = stepNum < currentStep;
        final isActive = stepNum == currentStep;
        final isLast = index == titles.length - 1;

        Widget connector(bool visible, bool done) => Expanded(
              child: Container(height: 2.h, color: visible ? (done ? successGreen : border) : Colors.transparent),
            );

        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  connector(index != 0, stepNum <= currentStep),
                  Container(
                    width: 32.w,
                    height: 32.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isActive ? const LinearGradient(colors: [primaryOrange, secondaryOrange]) : null,
                      color: isActive ? null : (isCompleted ? successGreen : AppColorsTheme.cardBg(context)),
                      border: Border.all(
                        color: isActive ? Colors.transparent : (isCompleted ? successGreen : border),
                        width: 1.5.w,
                      ),
                      boxShadow: isActive
                          ? [BoxShadow(color: primaryOrange.withValues(alpha: 0.35), blurRadius: 8.r, offset: const Offset(0, 3))]
                          : null,
                    ),
                    child: isCompleted
                        ? Icon(Icons.check_rounded, color: Colors.white, size: 16.sp)
                        : Text(
                            '$stepNum',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w900,
                              color: isActive ? Colors.white : AppColorsTheme.textMutedColor(context),
                            ),
                          ),
                  ),
                  connector(!isLast, stepNum < currentStep),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                titles[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: isActive || isCompleted ? FontWeight.w800 : FontWeight.w500,
                  color: isActive || isCompleted
                      ? AppColorsTheme.textMainColor(context)
                      : AppColorsTheme.textMutedColor(context),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
