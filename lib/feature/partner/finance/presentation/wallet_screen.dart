import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/circular_add_button.dart';
import '../../../../common_widget/hero_page_header.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../model/wallet_balance_model.dart';
import '../model/wallet_transaction_model.dart';
import 'wallet_transaction_details_screen.dart';
import 'widgets/wallet/wallet_top_up_sheet.dart';
import 'widgets/wallet/wallet_widgets.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

/// Wallet: balance card with Top up / Withdraw / Payouts, a deposit alert
/// when one is due, the balance breakdown and the filterable statement.
class _WalletScreenState extends State<WalletScreen> {
  WalletStatementFilter _filter = WalletStatementFilter.all;
  WalletBalanceResponseModel? _walletBalanceModel;
  WalletTransactionListModel? _walletTransactionListModel;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// [showLoader] is false for pull-to-refresh, which keeps the content.
  Future<void> _loadData({bool showLoader = true}) async {
    if (!mounted) return;
    if (showLoader) setState(() => _isLoading = true);
    await Future.wait([
      _fetchWalletBalance(),
      _fetchWalletTransactions(),
    ]);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _fetchWalletBalance() async {
    try {
      final res = await walletBalanceRxObj.fetchWalletBalance();
      if (mounted) setState(() => _walletBalanceModel = res);
    } catch (_) {}
  }

  Future<void> _fetchWalletTransactions() async {
    try {
      final res = await walletTransactionRxObj.fetchWalletTransactions();
      if (mounted) setState(() => _walletTransactionListModel = res);
    } catch (_) {}
  }

  void _showTopUpModal() => WalletTopUpSheet.show(context, onToppedUp: _loadData);

  Widget _buildHeroHeader(BuildContext context) {
    final balance = _walletBalanceModel?.data;
    return HeroPageHeader(
      title: 'Wallet',
      subtitle: 'What your account holds, and every movement behind it.',
      badge: WalletStateBadge(label: balance?.stateLabel, tone: balance?.stateTone),
    );
  }

  Widget _buildTopUpButton() => CircularAddButton(tooltip: 'top_up'.tr, onPressed: _showTopUpModal);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        floatingActionButton: _buildTopUpButton(),
        body: Column(
          children: [
            _buildHeroHeader(context),
            const Expanded(child: WalletShimmer()),
          ],
        ),
      );
    }

    final balance = _walletBalanceModel?.data;
    final transactions = _walletTransactionListModel?.data ?? const <WalletTransactionItemModel>[];
    final visible = transactions.where(_filter.matches).toList();

    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      floatingActionButton: _buildTopUpButton(),
      body: Column(
        children: [
          _buildHeroHeader(context),
          Expanded(
            child: RefreshIndicator(
              color: primaryOrange,
              onRefresh: () => _loadData(showLoader: false),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, CircularAddButton.scrollClearance),
                children: [
                  WalletBalanceHero(
                    balance: balance,
                    onTopUp: _showTopUpModal,
                    onWithdraw: () => Navigator.pushNamed(context, Routes.withdrawalsScreen),
                    onPayoutMethods: () => Navigator.pushNamed(context, Routes.payoutMethodsScreen),
                  ),
                  if (WalletDepositAlert.shouldShow(balance)) ...[
                    UIHelper.verticalSpace(14.h),
                    WalletDepositAlert(balance: balance!, onTopUp: _showTopUpModal),
                  ],
                  UIHelper.verticalSpace(16.h),
                  WalletBreakdownCard(balance: balance),
                  UIHelper.verticalSpace(24.h),
                  WalletStatementHeader(
                    count: transactions.length,
                    filter: _filter,
                    onChanged: (value) => setState(() => _filter = value),
                  ),
                  UIHelper.verticalSpace(12.h),
                  if (visible.isEmpty)
                    WalletNoTransactions(filtered: transactions.isNotEmpty)
                  else
                    WalletStatementCard(
                      transactions: visible,
                      onTap: (tx) {
                        if (tx.id == null) return;
                        WalletTransactionDetailsScreen.open(context, transaction: tx);
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
