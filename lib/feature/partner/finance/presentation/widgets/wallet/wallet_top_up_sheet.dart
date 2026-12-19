import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/error_message.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../networks/api_access.dart';
import '../../../../dashboard/presentation/widgets/checkout/checkout_payment_flow.dart';
import '../../../model/wallet_top_up_model.dart';
import '../finance_shared/finance_widgets.dart';

/// A top-up the sheet started: the gateway page and the amount sent.
class _StartedTopUp {
  final String paymentUrl;
  final String amountText;

  const _StartedTopUp(this.paymentUrl, this.amountText);
}

/// "Top up your wallet" sheet, following the mobile payments guide:
///
/// 1. `GET /wallet/top-up`: minimum, suggested amount and gateways.
/// 2. `POST /wallet/top-up {amount: "500.00", gateway}` → `redirect_url`.
/// 3. After the sheet closes, the gateway page and the server's verdict
///    ([CheckoutPaymentFlow.runWalletTopUp]).
class WalletTopUpSheet extends StatefulWidget {
  const WalletTopUpSheet({super.key});

  /// Opens the sheet, then runs the payment. [onToppedUp] reloads the
  /// wallet afterwards (whatever the outcome: a pending top-up may land).
  static Future<void> show(BuildContext context, {required VoidCallback onToppedUp}) async {
    final started = await showFinanceSheet<_StartedTopUp>(context, builder: (_) => const WalletTopUpSheet());
    if (started == null || !context.mounted) return;
    await CheckoutPaymentFlow.runWalletTopUp(context, paymentUrl: started.paymentUrl, amountText: started.amountText);
    onToppedUp();
  }

  @override
  State<WalletTopUpSheet> createState() => _WalletTopUpSheetState();
}

class _WalletTopUpSheetState extends State<WalletTopUpSheet> {
  final TextEditingController _amountController = TextEditingController();
  WalletTopUpOptions? _options;
  String? _loadError;
  bool _isLoading = true;
  String? _gateway;
  String? _amountError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final options = await walletTopUpRxObj.fetchTopUpOptions();
      if (!mounted) return;
      final suggested = options.suggested;
      setState(() {
        _options = options;
        _isLoading = false;
        _gateway = options.gateways.isEmpty ? null : options.gateways.first.value;
        if (_amountController.text.isEmpty && suggested != null && suggested.amount > 0) {
          _amountController.text = suggested.amount.toStringAsFixed(2);
        }
      });
    } catch (e) {
      if (!mounted) return;
      final message = e.apiErrorMessage;
      setState(() {
        _isLoading = false;
        _loadError = message.isEmpty || message.contains('DioException') ? 'Could not load top-up options.' : message;
      });
    }
  }

  Future<void> _proceed() async {
    final options = _options;
    final gateway = _gateway;
    if (options == null || gateway == null) return;
    final problem = options.amountProblem(_amountController.text);
    setState(() => _amountError = problem);
    if (problem != null) return;

    // Taka as a decimal string with two places, as the API expects.
    final amount = double.parse(_amountController.text.trim()).toStringAsFixed(2);
    setState(() => _isSubmitting = true);
    try {
      final res = await walletTopUpRxObj.topUpWallet({'amount': amount, 'gateway': gateway});
      if (!mounted) return;
      if (!res.hasGatewayPage) {
        setState(() => _isSubmitting = false);
        ToastUtil.showErrorMessage(res.message ?? 'The payment page is not available. Please try again.');
        return;
      }
      Navigator.pop(context, _StartedTopUp(res.redirectUrl!, '৳$amount'));
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final message = e.apiErrorMessage;
      ToastUtil.showErrorMessage(message.isNotEmpty ? message : 'Could not start the top-up');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, MediaQuery.of(context).viewInsets.bottom + 30.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FinanceSheetHeader(title: 'Top up your wallet'.tr, onClose: () => Navigator.pop(context)),
          UIHelper.verticalSpace(16.h),
          if (_isLoading)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 32.h),
              child: const Center(child: CircularProgressIndicator(color: primaryOrange, strokeWidth: 2)),
            )
          else if (_loadError != null)
            _LoadError(message: _loadError!, onRetry: _loadOptions)
          else
            ..._form(_options!),
        ],
      ),
    );
  }

  List<Widget> _form(WalletTopUpOptions options) {
    final muted = AppColorsTheme.textMutedColor(context);
    final minimum = options.minimum;
    final suggested = options.suggested;
    final selected = options.gateways.where((g) => g.value == _gateway).firstOrNull;

    return [
      FinanceSheetLabel('Enter Top-up Amount (BDT)'.tr),
      UIHelper.verticalSpace(6.h),
      FinanceAmountField(controller: _amountController),
      if (_amountError != null) ...[
        UIHelper.verticalSpace(6.h),
        Text(_amountError!.tr, style: TextStyle(fontSize: 11.5.sp, color: errorRed, fontWeight: FontWeight.w600)),
      ],
      UIHelper.verticalSpace(8.h),
      Wrap(
        spacing: 8.w,
        runSpacing: 6.h,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (minimum != null && minimum.amount > 0)
            Text(
              '${'Minimum'.tr} ${minimum.display}',
              style: TextStyle(fontSize: 11.5.sp, color: muted, fontWeight: FontWeight.w600),
            ),
          if (suggested != null && suggested.amount > 0)
            ActionChip(
              label: Text('${'Suggested'.tr} ${suggested.display}'),
              labelStyle: TextStyle(fontSize: 11.5.sp, color: primaryOrange, fontWeight: FontWeight.w700),
              backgroundColor: primaryOrange.withValues(alpha: 0.1),
              side: BorderSide(color: primaryOrange.withValues(alpha: 0.3)),
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _amountController.text = suggested.amount.toStringAsFixed(2);
                _amountError = null;
              }),
            ),
        ],
      ),
      UIHelper.verticalSpace(16.h),
      FinanceSheetLabel('Select Payment Gateway'.tr),
      UIHelper.verticalSpace(8.h),
      if (options.gateways.isEmpty)
        Text(
          'No payment gateway is available right now.'.tr,
          style: TextStyle(fontSize: 12.5.sp, color: muted),
        )
      else
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final g in options.gateways)
              _GatewayChip(
                label: g.label,
                selected: g.value == _gateway,
                onSelected: () => setState(() => _gateway = g.value),
              ),
          ],
        ),
      if (selected?.conversionNotice != null) ...[
        UIHelper.verticalSpace(8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 14.sp, color: infoBlue),
            UIHelper.horizontalSpace(6.w),
            Expanded(
              child: Text(
                selected!.conversionNotice!,
                style: TextStyle(fontSize: 11.5.sp, height: 1.4, color: muted),
              ),
            ),
          ],
        ),
      ],
      UIHelper.verticalSpace(24.h),
      FinanceSubmitButton(
        label: 'Proceed to Payment'.tr,
        isLoading: _isSubmitting,
        onPressed: options.gateways.isEmpty ? () {} : _proceed,
      ),
    ];
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.cloud_off_rounded, size: 32.sp, color: errorRed),
            UIHelper.verticalSpace(8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
            ),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('retry'.tr),
              style: TextButton.styleFrom(foregroundColor: primaryOrange),
            ),
          ],
        ),
      ),
    );
  }
}

class _GatewayChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _GatewayChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: primaryOrange,
      backgroundColor: AppColorsTheme.background(context),
      labelStyle: TextStyle(
        fontSize: 12.sp,
        color: selected ? Colors.white : AppColorsTheme.textMainColor(context),
        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
