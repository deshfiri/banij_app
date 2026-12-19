import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/all_routes.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../providers/dashboard_provider.dart';
import '../../../model/onboarding_model.dart';
import '../approval_status_card_widget.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../dashboard_shimmer.dart';
import '../package_selection_widget.dart';
import '../status_card_widget.dart';
import 'account_setup_header.dart';
import '../../../../../shared/dashboard/presentation/widgets/custom_bottom_nav_bar.dart';

/// The Home tab until the business account is activated: the step the
/// server reports — KYC → package (and payment) → approval. Nothing here
/// unlocks the dashboard; only an approved, activated account does. Pull
/// down to check again.
class AccountSetupView extends StatelessWidget {
  const AccountSetupView({super.key});

  static String _title(int step) {
    if (step <= AccountSetupStep.verify) return 'Verify your email address'.tr;
    if (step == AccountSetupStep.package) return 'Select Subscription Package'.tr;
    if (step >= AccountSetupStep.approval) return 'Account Under Review'.tr;
    return 'setting_up_account'.tr;
  }

  Future<void> _refresh(DashboardProvider provider) => Future.wait([
    provider.refreshAccountSetup(),
    if (provider.currentStep == AccountSetupStep.package) provider.fetchPackages(),
  ]);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    if (!provider.isSetupLoaded) {
      return provider.isRefreshingSetup
          ? const DashboardShimmer()
          : _LoadFailedView(onRetry: provider.refreshAccountSetup);
    }

    final data = provider.onboardingModel?.data;
    final step = provider.currentStep;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => _refresh(provider),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AccountSetupHeader(title: _title(step), currentStep: step, isApproved: false),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h + CustomBottomNavBar.contentClearance(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Why the account can't go on, or the reviewer's message
                  // (e.g. KYC sent back). Step 5 shows it in its own card.
                  if (step < AccountSetupStep.approval && (data?.blockedReason ?? data?.feedback) != null) ...[
                    _NoticeCard(message: (data!.blockedReason ?? data.feedback)!),
                    UIHelper.verticalSpace(16.h),
                  ],
                  // Email verification was skipped: a reminder, since the
                  // server may hold approval until the address is verified.
                  if (step > AccountSetupStep.verify && provider.needsEmailReminder) ...[
                    _NoticeCard(
                      icon: Icons.mark_email_unread_outlined,
                      color: infoBlue,
                      message: 'Your email address is not verified yet. Open the link we emailed you so your account can be approved.'
                          .tr,
                      action: _ResendEmailButton(provider: provider, compact: true),
                    ),
                    UIHelper.verticalSpace(16.h),
                  ],
                  ..._stepContent(context, provider, data, step),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _stepContent(BuildContext context, DashboardProvider provider, OnboardingDataModel? data, int step) {
    // Email verification: skippable ("Skip for now" → the next step, the
    // package once KYC is handed in). Mobile number verification is optional
    // and never shown as a step.
    if (step <= AccountSetupStep.verify) {
      final email = provider.accountModel?.data?.email;
      final serverAsksEmail = data?.action?.screen?.toLowerCase().contains('email') == true;
      return [
        _NoticeCard(
          icon: Icons.mark_email_unread_outlined,
          color: infoBlue,
          title: serverAsksEmail
              ? (data?.action?.label ?? 'Verify your email address'.tr)
              : 'Verify your email address'.tr,
          message: email == null || email.isEmpty
              ? 'We emailed you a verification link. You can verify any time — tap Skip for now to continue.'.tr
              : 'We sent a verification link to @email. You can verify any time — tap Skip for now to continue.'
                    .trParams({'email': email}),
        ),
        UIHelper.verticalSpace(24.h),
        GradientButton(
          label: 'Skip for now'.tr,
          trailingIcon: Icons.arrow_forward_rounded,
          isLoading: provider.isSkippingEmail,
          onPressed: provider.skipEmailVerification,
        ),
        UIHelper.verticalSpace(12.h),
        _ResendEmailButton(provider: provider),
      ];
    }

    // KYC documents.
    if (step == AccountSetupStep.kyc) {
      return [
        StatusCardWidget(statusHighlight: data?.status?.label),
        UIHelper.verticalSpace(24.h),
        GradientButton(
          label: 'submit_kyc'.tr,
          trailingIcon: Icons.upload_file_rounded,
          // The KYC screen moves the account on to the package step once the
          // documents are submitted for review.
          onPressed: () => Navigator.pushNamed(context, Routes.kycVerificationScreen),
        ),
      ];
    }

    // Package and its activation payment.
    if (step == AccountSetupStep.package) return const [PackageSelectionWidget()];

    // Waiting for the review team (package paid). Checked every few
    // seconds: once approved, the dashboard opens by itself.
    return [
      _ApprovalWatcher(
        child: ApprovalStatusCardWidget(
          badgeLabel: data?.status?.label ?? 'Under review'.tr,
          tone: data?.status?.tone,
          message:
              data?.feedback ??
              data?.blockedReason ??
              'Your documents and package are with our review team. Your dashboard unlocks as soon as your account is approved.'
                  .tr,
        ),
      ),
      UIHelper.verticalSpace(24.h),
      _CheckAgainButton(
        provider: provider,
        label: 'Check approval status'.tr,
        stillWaitingMessage: 'Your account is still under review.'.tr,
      ),
    ];
  }
}

/// While the approval step is on screen, asks the server every 20 seconds
/// (app in the foreground only) whether the account was approved; the
/// dashboard then replaces Account setup by itself.
class _ApprovalWatcher extends StatefulWidget {
  final Widget child;

  const _ApprovalWatcher({required this.child});

  @override
  State<_ApprovalWatcher> createState() => _ApprovalWatcherState();
}

class _ApprovalWatcherState extends State<_ApprovalWatcher> {
  static const Duration _interval = Duration(seconds: 20);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted || WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
      context.read<DashboardProvider>().checkApprovalStatus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Reloads the account's status; tells the person when nothing changed.
class _CheckAgainButton extends StatelessWidget {
  final DashboardProvider provider;
  final String label;
  final String? stillWaitingMessage;

  const _CheckAgainButton({required this.provider, required this.label, this.stillWaitingMessage});

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      label: label,
      trailingIcon: Icons.refresh_rounded,
      isLoading: provider.isRefreshingSetup,
      onPressed: () async {
        final stepBefore = provider.currentStep;
        await provider.refreshAccountSetup();
        if (stillWaitingMessage != null && !provider.isActivated && provider.currentStep == stepBefore) {
          ToastUtil.showInfoMessage(stillWaitingMessage!);
        }
      },
    );
  }
}

/// Sends a fresh verification link; one spinner, in the button. Full-width
/// outlined on the email step, a small text button in the reminder.
class _ResendEmailButton extends StatelessWidget {
  final DashboardProvider provider;
  final bool compact;

  const _ResendEmailButton({required this.provider, this.compact = false});

  Future<void> _resend() async {
    final error = await provider.resendVerificationEmail();
    if (error == null) {
      ToastUtil.showSuccessMessage('Verification email sent. Check your inbox.'.tr);
    } else {
      ToastUtil.showInfoMessage(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = provider.isResendingEmail;
    if (compact) {
      return TextButton(
        onPressed: busy ? null : _resend,
        style: TextButton.styleFrom(
          foregroundColor: primaryOrange,
          padding: EdgeInsets.zero,
          minimumSize: Size(0, 32.h),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: busy
            ? SizedBox.square(
                dimension: 16.w,
                child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange),
              )
            : Text(
                'Resend verification email'.tr,
                style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800),
              ),
      );
    }
    return SizedBox(
      height: 48.h,
      child: OutlinedButton(
        onPressed: busy ? null : _resend,
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          side: BorderSide(color: primaryOrange.withValues(alpha: busy ? 0.3 : 0.6)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        ),
        child: busy
            ? SizedBox.square(
                dimension: 20.w,
                child: const CircularProgressIndicator(strokeWidth: 2.2, color: primaryOrange),
              )
            : Text(
                'Resend verification email'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
              ),
      ),
    );
  }
}

/// Tinted message card (amber by default).
class _NoticeCard extends StatelessWidget {
  final String? title;
  final String message;
  final IconData icon;
  final Color color;

  /// Shown under the message (e.g. a resend button).
  final Widget? action;

  const _NoticeCard({
    this.title,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.color = warningYellow,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: DashboardCardDecoration.of(context, radius: 18).copyWith(
        color: color.withValues(alpha: isDark ? 0.16 : 0.08),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20.sp, color: color),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                  UIHelper.verticalSpace(4.h),
                ],
                Text(
                  message,
                  style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: AppColorsTheme.textMainColor(context)),
                ),
                if (action != null) ...[UIHelper.verticalSpace(4.h), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `/onboarding` could not be loaded (e.g. offline): say so instead of
/// guessing a step.
class _LoadFailedView extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _LoadFailedView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 44.sp, color: AppColorsTheme.textMutedColor(context)),
            UIHelper.verticalSpace(12.h),
            Text(
              'We could not load your account setup.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(6.h),
            Text(
              'Check your internet connection and try again.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
            ),
            UIHelper.verticalSpace(18.h),
            SizedBox(
              width: 200.w,
              child: GradientButton(
                label: 'retry'.tr,
                trailingIcon: Icons.refresh_rounded,
                height: 46.h,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
