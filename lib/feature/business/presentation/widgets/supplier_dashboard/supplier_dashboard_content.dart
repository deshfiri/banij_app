import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/image_const.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../model/supplier_dashboard_model.dart';
import 'supplier_approval_card.dart';
import 'supplier_dashboard_states.dart';
import 'supplier_earnings_card.dart';
import 'supplier_overview_stats.dart';
import 'supplier_recent_activity_card.dart';

/// Body of the supplier dashboard below the hero. A skeleton during the
/// first load and an error card if it failed; otherwise approval progress
/// (until the account can trade) or business totals (once it can),
/// earnings, quick access and recent wallet activity.
class SupplierDashboardContent extends StatelessWidget {
  final SupplierDashboardData? data;
  final bool isLoading;

  /// Set when the last load failed (empty: no readable reason).
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onOpenApplication;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenAccount;

  const SupplierDashboardContent({
    super.key,
    required this.data,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.onOpenApplication,
    required this.onOpenHistory,
    required this.onOpenAccount,
  });

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    if (data == null) {
      final error = this.error;
      if (isLoading || error == null) return const SupplierDashboardSkeleton();
      return SupplierDashboardErrorCard(message: error, onRetry: onRetry);
    }

    final profile = data.profile;
    final wallet = data.wallet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!profile.isOperational) ...[
          SupplierApprovalCard(
            state: SupplierApprovalState.of(profile.status),
            statusLabel: profile.statusLabel,
            onOpenApplication: onOpenApplication,
            onViewHistory: onOpenHistory,
          ),
          UIHelper.verticalSpace(24.h),
        ] else ...[
          DashboardSectionHeader(title: 'supplier_business_overview'.tr),
          UIHelper.verticalSpace(12.h),
          SupplierOverviewStats(counts: data.counts),
          UIHelper.verticalSpace(24.h),
        ],
        DashboardSectionHeader(title: 'supplier_earnings'.tr),
        UIHelper.verticalSpace(12.h),
        SupplierEarningsCard(wallet: wallet, onRetry: onRetry),
        UIHelper.verticalSpace(24.h),
        DashboardSectionHeader(title: 'Quick Access'.tr),
        UIHelper.verticalSpace(12.h),
        QuickAccessGrid(
          tiles: [
            QuickAccessTile(title: 'supplier_qa_kyc'.tr, iconAsset: verificationIconAsset, onTap: onOpenApplication),
            QuickAccessTile(title: 'supplier_qa_history'.tr, iconAsset: receiptIconAsset, onTap: onOpenHistory),
            QuickAccessTile(title: 'account'.tr, iconAsset: subscriptionIconAsset, onTap: onOpenAccount),
          ],
        ),
        // Shares the wallet request: nothing to list when it failed (the
        // earnings card already offers a retry).
        if (wallet != null) ...[
          UIHelper.verticalSpace(24.h),
          DashboardSectionHeader(title: 'supplier_recent_activity'.tr),
          UIHelper.verticalSpace(12.h),
          SupplierRecentActivityCard(entries: wallet.recentEntries),
        ],
      ],
    );
  }
}
