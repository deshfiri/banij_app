import 'package:flutter/material.dart';

import '../../../../../../constants/image_const.dart';
import '../../../../../../helpers/all_routes.dart';
import '../../../../../../helpers/auth_routing.dart';
import '../../../../../partner/finance/presentation/invoices_receipts_screen.dart';

/// One finance shortcut. [titleKey] is a translation key.
class FinanceAction {
  final String titleKey;
  final String iconAsset;
  final bool showForSupplier;
  final void Function(BuildContext context) open;

  const FinanceAction({
    required this.titleKey,
    required this.iconAsset,
    this.showForSupplier = true,
    required this.open,
  });

  /// Wallet, withdrawals, payout methods, invoices, receipts.
  static final List<FinanceAction> all = [
    FinanceAction(
      titleKey: 'Wallet',
      iconAsset: walletModuleIconAsset,
      open: (ctx) => Navigator.pushNamed(ctx, Routes.walletScreen),
    ),
    FinanceAction(
      titleKey: 'Withdrawals',
      iconAsset: withdrawalsIconAsset,
      open: (ctx) => Navigator.pushNamed(
        ctx,
        AuthRouting.hasSupplierSession
            ? Routes.supplierWithdrawalsScreen
            : Routes.withdrawalsScreen,
      ),
    ),
    FinanceAction(
      titleKey: 'Payout methods',
      iconAsset: payoutMethodsIconAsset,
      open: (ctx) => Navigator.pushNamed(
        ctx,
        AuthRouting.hasSupplierSession
            ? Routes.supplierPayoutMethodsScreen
            : Routes.payoutMethodsScreen,
      ),
    ),
    FinanceAction(
      titleKey: 'Invoice',
      iconAsset: invoiceIconAsset,
      showForSupplier: false,
      open: (ctx) => InvoicesReceiptsScreen.open(ctx, initialTab: 'Invoices'),
    ),
    FinanceAction(
      titleKey: 'Receipts',
      iconAsset: receiptIconAsset,
      showForSupplier: false,
      open: (ctx) => InvoicesReceiptsScreen.open(ctx, initialTab: 'Receipts'),
    ),
  ];
}
