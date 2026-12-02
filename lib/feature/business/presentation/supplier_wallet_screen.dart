import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_dashboard_api.dart';
import '../model/supplier_dashboard_model.dart';

class SupplierWalletScreen extends StatefulWidget {
  const SupplierWalletScreen({super.key});

  @override
  State<SupplierWalletScreen> createState() => _SupplierWalletScreenState();
}

class _SupplierWalletScreenState extends State<SupplierWalletScreen> {
  SupplierWalletModel? _wallet;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch({bool showLoader = true}) async {
    if (showLoader) setState(() => _isLoading = true);
    SupplierWalletModel? wallet;
    try {
      wallet = await SupplierDashboardApi.instance.fetchWallet();
    } catch (_) {}

    try {
      final statement = await SupplierDashboardApi.instance
          .fetchWalletTransactions();
      wallet = SupplierWalletModel(
        balances: wallet?.balances ?? statement.balances,
        payables: wallet?.payables ?? statement.payables,
        recentEntries: statement.recentEntries.isNotEmpty
            ? statement.recentEntries
            : wallet?.recentEntries ?? const [],
      );
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _wallet = wallet;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _wallet;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_wallet_title'.tr,
              subtitle: 'supplier_wallet_subtitle'.tr,
            ),
            Expanded(
              child: _isLoading
                  ? const _SupplierWalletShimmer()
                  : RefreshIndicator(
                      color: primaryOrange,
                      onRefresh: () => _fetch(showLoader: false),
                      child: wallet == null
                          ? LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: SizedBox(
                                      height: constraints.maxHeight,
                                      child: EmptyStateWidget(
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        message:
                                            'Could not load your wallet'.tr,
                                      ),
                                    ),
                                  ),
                            )
                          : ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                16.w,
                                18.h,
                                16.w,
                                28.h,
                              ),
                              children: [
                                _SupplierBalanceCard(wallet: wallet),
                                UIHelper.verticalSpace(14.h),
                                _SupplierPayablesCard(wallet: wallet),
                                UIHelper.verticalSpace(22.h),
                                Text(
                                  'supplier_wallet_statement'.tr,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w900,
                                    color: AppColorsTheme.textMainColor(
                                      context,
                                    ),
                                  ),
                                ),
                                UIHelper.verticalSpace(10.h),
                                if (wallet.recentEntries.isEmpty)
                                  const EmptyStateWidget(
                                    icon: Icons.receipt_long_outlined,
                                    message: 'No wallet transactions yet',
                                  )
                                else
                                  for (final entry in wallet.recentEntries)
                                    _SupplierLedgerTile(entry: entry),
                              ],
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupplierBalanceCard extends StatelessWidget {
  final SupplierWalletModel wallet;

  const _SupplierBalanceCard({required this.wallet});

  @override
  Widget build(BuildContext context) {
    final balances = wallet.balances;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.heroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.22),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'supplier_available_balance'.tr,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          UIHelper.verticalSpace(4.h),
          Text(
            (balances?.available ?? SupplierMoney.zero).display,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          UIHelper.verticalSpace(16.h),
          Row(
            children: [
              Expanded(
                child: _BalanceMetric(
                  label: 'Total',
                  value: (balances?.total ?? SupplierMoney.zero).display,
                ),
              ),
              Expanded(
                child: _BalanceMetric(
                  label: 'Available',
                  value: (balances?.available ?? SupplierMoney.zero).display,
                ),
              ),
              Expanded(
                child: _BalanceMetric(
                  label: 'Reserved',
                  value: (balances?.reserved ?? SupplierMoney.zero).display,
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(16.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                Routes.supplierWithdrawalsScreen,
              ),
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: Text(
                'supplier_withdrawal_request'.tr,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: primaryOrange,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceMetric extends StatelessWidget {
  final String label;
  final String value;

  const _BalanceMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
        UIHelper.verticalSpace(2.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _SupplierPayablesCard extends StatelessWidget {
  final SupplierWalletModel wallet;

  const _SupplierPayablesCard({required this.wallet});

  @override
  Widget build(BuildContext context) {
    final payables = wallet.payables;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: primaryOrange.withValues(alpha: 0.20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PayableMetric(
              label: 'supplier_payable_pending'.tr,
              value: (payables.pending ?? SupplierMoney.zero).display,
              color: warningYellow,
            ),
          ),
          Expanded(
            child: _PayableMetric(
              label: 'supplier_payable_eligible'.tr,
              value: (payables.eligible ?? SupplierMoney.zero).display,
              color: primaryOrange,
            ),
          ),
          Expanded(
            child: _PayableMetric(
              label: 'supplier_payable_settled'.tr,
              value: (payables.settled ?? SupplierMoney.zero).display,
              color: successGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayableMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _PayableMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            UIHelper.horizontalSpace(5.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(5.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w900,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _SupplierLedgerTile extends StatelessWidget {
  final SupplierLedgerEntry entry;

  const _SupplierLedgerTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = entry.isCredit ? successGreen : errorRed;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              entry.isCredit
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: color,
              size: 18.sp,
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (entry.description.isNotEmpty)
                  Text(
                    entry.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          Text(
            entry.amount?.display ?? '৳0.00',
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplierWalletShimmer extends StatelessWidget {
  const _SupplierWalletShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 28.h),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Container(
          height: 210.h,
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(22.r),
          ),
        ),
        UIHelper.verticalSpace(14.h),
        Container(
          height: 100.h,
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
      ],
    );
  }
}
