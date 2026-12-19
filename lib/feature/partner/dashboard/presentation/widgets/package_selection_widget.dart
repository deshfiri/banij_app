import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/all_routes.dart';
import '../../../../../helpers/toast.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../../providers/dashboard_provider.dart';
import '../../../package/model/package_model.dart';
import '../../model/onboarding_model.dart';
import '../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Account setup step 4: pick a package, then pay its activation. Continue
/// chooses it on the server (`POST /packages/{slug}/select`) and opens the
/// activation payment; once paid the account waits for approval (step 5).
/// The dashboard unlocks only when the account is approved.
class PackageSelectionWidget extends StatelessWidget {
  const PackageSelectionWidget({super.key});

  static Future<void> _continue(BuildContext context, List<PackageItemModel> packages) async {
    final provider = context.read<DashboardProvider>();
    if (packages.isEmpty || provider.isChoosingPackage) return;
    final pkg = packages[provider.selectedPackageIndex.clamp(0, packages.length - 1)];
    final slug = pkg.slug;
    if (slug == null || slug.isEmpty) return;
    if (pkg.canSelect == false) {
      ToastUtil.showErrorMessage(pkg.blockedReason ?? 'This package is not available right now.'.tr);
      return;
    }

    final error = await provider.choosePackage(slug);
    if (!context.mounted) return;
    if (error != null) {
      ToastUtil.showErrorMessage(error);
      return;
    }
    if (provider.hasPayableActivation) {
      await Navigator.pushNamed(context, Routes.activationCheckoutScreen);
      // Paid: the checkout reopened the dashboard and this screen is gone.
      if (!context.mounted) return;
    }
    // Where the account is now (approval after paying or a free package).
    await provider.refreshAccountSetup();
    if (!context.mounted) return;
    final stillHere = !provider.isActivated && provider.currentStep == AccountSetupStep.package;
    if (stillHere && !provider.hasPayableActivation && provider.activationError != null) {
      ToastUtil.showErrorMessage(provider.activationError!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final response = dashboardProvider.packageResponse;
    final apiPackages = response?.data ?? const <PackageItemModel>[];
    final chosenSlug = response?.selectedSlug;
    final busy = dashboardProvider.isChoosingPackage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Select Your Business Package'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
            color: AppColorsTheme.textMainColor(context),
          ),
        ),
        UIHelper.verticalSpace(4.h),
        Text(
          'Choose the plan that fits your business to complete setup'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w500, color: AppColorsTheme.textMutedColor(context)),
        ),
        UIHelper.verticalSpace(18.h),
        if (response == null)
          _buildPackageShimmer(context)
        else if (apiPackages.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Text(
              'No packages are available right now. Pull down to refresh.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMutedColor(context)),
            ),
          )
        else
          for (int index = 0; index < apiPackages.length; index++)
            Builder(builder: (context) {
              final pkg = apiPackages[index];
              return _PackageCard(
                name: pkg.name ?? 'Package'.tr,
                priceText: pkg.fee?.formatted ?? (pkg.fee?.amount != null ? '৳ ${pkg.fee!.amount} / mo' : 'Free'.tr),
                description: pkg.shortDescription,
                features: pkg.features ?? const [],
                payableText: pkg.payableNow?.formatted ?? pkg.activationTotal?.formatted,
                note: pkg.canSelect == false
                    ? pkg.blockedReason ?? 'This package is not available right now.'.tr
                    : (pkg.slug != null && pkg.slug == chosenSlug ? 'Chosen — payment pending'.tr : null),
                isSelected: dashboardProvider.selectedPackageIndex == index,
                isPopular: pkg.slug?.toLowerCase().contains('professional') == true || index == 1,
                onTap: busy ? null : () => dashboardProvider.setSelectedPackage(index),
              );
            }),
        UIHelper.verticalSpace(8.h),
        GradientButton(
          label: 'Continue to payment'.tr,
          trailingIcon: Icons.arrow_forward_rounded,
          isLoading: busy,
          onPressed: () => _continue(context, apiPackages),
        ),
      ],
    );
  }

  Widget _buildPackageShimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColorsTheme.shimmerBase(context),
      highlightColor: AppColorsTheme.shimmerHighlight(context),
      child: Column(
        children: List.generate(
          2,
          (_) => Container(
            margin: EdgeInsets.only(bottom: 14.h),
            height: 140.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
          ),
        ),
      ),
    );
  }
}

/// Selectable package card; selected = orange border + tinted surface.
class _PackageCard extends StatelessWidget {
  final String name;
  final String priceText;
  final String? description;
  final List<String> features;

  /// What activation costs today (server-formatted), when sent.
  final String? payableText;

  /// Short line under the price: why it can't be chosen, or that it is the
  /// chosen package awaiting payment.
  final String? note;
  final bool isSelected;
  final bool isPopular;
  final VoidCallback? onTap;

  const _PackageCard({
    required this.name,
    required this.priceText,
    required this.description,
    required this.features,
    this.payableText,
    this.note,
    required this.isSelected,
    required this.isPopular,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = DashboardCardDecoration.of(context);
    final decoration = isSelected
        ? base.copyWith(
            color: isDark ? AppColorsTheme.cardBg(context) : lightBackground,
            border: Border.all(color: primaryOrange, width: 2.w),
            boxShadow: [
              BoxShadow(color: primaryOrange.withValues(alpha: 0.18), blurRadius: 14.r, offset: const Offset(0, 5)),
            ],
          )
        : base;

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      // The decoration sits below the transparent Material so the ink splash
      // is painted on top of the card surface instead of hidden behind it.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20.r),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                        color: isSelected ? primaryOrange : AppColorsTheme.textMutedColor(context),
                        size: 20.sp,
                      ),
                      UIHelper.horizontalSpace(10.w),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                      ),
                      if (isPopular)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star_rounded, size: 11.sp, color: Colors.white),
                              UIHelper.horizontalSpace(3.w),
                              Text(
                                'MOST POPULAR'.tr,
                                style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w900, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  UIHelper.verticalSpace(10.h),
                  Text(priceText, style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w900, color: primaryOrange)),
                  if (payableText != null) ...[
                    UIHelper.verticalSpace(2.h),
                    Text(
                      'Activation today: @amount'.trParams({'amount': payableText!}),
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context)),
                    ),
                  ],
                  if (note != null) ...[
                    UIHelper.verticalSpace(4.h),
                    Text(
                      note!,
                      style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: warningYellow),
                    ),
                  ],
                  if (description != null && description!.isNotEmpty) ...[
                    UIHelper.verticalSpace(4.h),
                    Text(
                      description!,
                      style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
                    ),
                  ],
                  if (features.isNotEmpty) ...[
                    UIHelper.verticalSpace(10.h),
                    Divider(color: AppColorsTheme.borderColor(context), height: 1),
                    UIHelper.verticalSpace(10.h),
                    for (final feature in features)
                      Padding(
                        padding: EdgeInsets.only(bottom: 6.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle_rounded, size: 16.sp, color: successGreen),
                            UIHelper.horizontalSpace(8.w),
                            Expanded(
                              child: Text(
                                feature,
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorsTheme.textMainColor(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
