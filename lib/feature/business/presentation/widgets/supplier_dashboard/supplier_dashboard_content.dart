import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../helpers/ui_helpers.dart';
import '../../../../dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../../../model/supplier_dashboard_model.dart';
import 'supplier_approval_card.dart';
import 'supplier_dashboard_states.dart';
import 'supplier_earnings_card.dart';
import 'supplier_overview_stats.dart';
import 'supplier_quick_actions.dart';
import 'supplier_recent_activity_card.dart';

/// Body of the supplier dashboard below the hero.
class SupplierDashboardContent extends StatelessWidget {
  final SupplierDashboardData? data;
  final bool isLoading;

  /// Set when the last load failed (empty: no readable reason).
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onOpenApplication;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenAccount;

  /// The Operations tab (listings, stock, fulfilment).
  final VoidCallback? onOpenOperations;

  /// The Finance tab (wallet, statement, withdrawals).
  final VoidCallback? onOpenFinance;

  const SupplierDashboardContent({
    super.key,
    required this.data,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.onOpenApplication,
    required this.onOpenHistory,
    required this.onOpenAccount,
    this.onOpenOperations,
    this.onOpenFinance,
  });

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    if (data == null) {
      final error = this.error;
      if (isLoading || error == null) return const SupplierDashboardSkeleton();
      return SupplierDashboardErrorCard(message: error, onRetry: onRetry);
    }

    final summary = data.summary;
    final snapshot = data.snapshot;
    final wallet = data.wallet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Application status (a slim strip once approved)
        SupplierApprovalCard(
          state: SupplierApprovalState.of(summary.status),
          statusLabel: summary.statusLabel,
          onOpenApplication: onOpenApplication,
          onViewHistory: onOpenHistory,
        ),
        UIHelper.verticalSpace(16.h),

        // 2. Earnings near the top for quick financial visibility.
        DashboardSectionHeader(
          title: 'supplier_earnings'.tr,
          actionLabel: onOpenFinance == null ? null : 'supplier_view_wallet'.tr,
          onAction: onOpenFinance,
        ),
        UIHelper.verticalSpace(12.h),
        SupplierEarningsCard(
          payables: snapshot?.payables ?? const SupplierPayableTotals(),
          balances: snapshot?.wallet,
        ),
        UIHelper.verticalSpace(24.h),

        // 3. Shortcuts
        DashboardSectionHeader(title: 'Quick Access'.tr),
        UIHelper.verticalSpace(12.h),
        SupplierQuickActions(
          onOperations: onOpenOperations ?? onOpenAccount,
          onWallet: onOpenFinance ?? onOpenAccount,
          onApplication: onOpenApplication,
        ),
        UIHelper.verticalSpace(24.h),

        // 4. Active listings, approved offers, stock available, and what
        // awaits review
        DashboardSectionHeader(title: 'supplier_business_overview'.tr),
        UIHelper.verticalSpace(12.h),
        SupplierOverviewStats(
          counts: data.counts,
          isOperational: summary.isOperational,
        ),
        UIHelper.verticalSpace(24.h),

        // 5. Recent activity shares the wallet request.
        if (wallet != null) ...[
          // UIHelper.verticalSpace(5.h),
          DashboardSectionHeader(
            title: 'supplier_recent_activity'.tr,
            actionLabel: onOpenFinance == null || wallet.recentEntries.isEmpty
                ? null
                : 'supplier_view_all'.tr,
            onAction: onOpenFinance,
          ),
          UIHelper.verticalSpace(12.h),
          SupplierRecentActivityCard(entries: wallet.recentEntries),
        ],
      ],
    );
  }
}
