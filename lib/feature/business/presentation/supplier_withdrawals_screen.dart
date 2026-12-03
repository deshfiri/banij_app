import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_search_field.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_withdrawal_api.dart';
import '../model/supplier_withdrawal_model.dart';

class SupplierWithdrawalsScreen extends StatefulWidget {
  const SupplierWithdrawalsScreen({super.key});

  @override
  State<SupplierWithdrawalsScreen> createState() =>
      _SupplierWithdrawalsScreenState();
}

class _SupplierWithdrawalsScreenState extends State<SupplierWithdrawalsScreen> {
  final TextEditingController _searchController = TextEditingController();
  SupplierWithdrawalOptionsModel _options =
      const SupplierWithdrawalOptionsModel();
  List<SupplierWithdrawalModel> _withdrawals = const [];
  bool _isLoading = true;
  bool _isLoadingOptions = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch({bool showLoader = true}) async {
    if (showLoader) setState(() => _isLoading = true);
    try {
      final withdrawals = await SupplierWithdrawalApi.instance
          .fetchWithdrawals();
      if (mounted) setState(() => _withdrawals = withdrawals);
    } catch (_) {
      if (mounted) setState(() => _withdrawals = const []);
    } finally {
      if (mounted && showLoader) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchOptions() async {
    setState(() => _isLoadingOptions = true);
    try {
      final options = await SupplierWithdrawalApi.instance.fetchOptions();
      if (mounted) setState(() => _options = options);
    } catch (_) {
      if (mounted) {
        setState(() => _options = const SupplierWithdrawalOptionsModel());
      }
    } finally {
      if (mounted) setState(() => _isLoadingOptions = false);
    }
  }

  Future<void> _openRequestSheet() async {
    await _fetchOptions();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SupplierWithdrawalRequestSheet(
        options: _options,
        isLoading: _isLoadingOptions,
        onSubmitted: () => _fetch(showLoader: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _withdrawals
        .where((item) => item.matches(_query))
        .toList(growable: false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_withdrawals_title'.tr,
              subtitle: 'supplier_withdrawals_subtitle'.tr,
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: HeroSearchField(
                controller: _searchController,
                hintText: 'Search withdrawals...'.tr,
                onChanged: (value) => setState(() => _query = value),
                onCleared: () => setState(() => _query = ''),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _fetch(showLoader: false),
                child: _isLoading
                    ? const _WithdrawalShimmer()
                    : filtered.isEmpty
                    ? LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: constraints.maxHeight,
                                child: EmptyStateWidget(
                                  icon: Icons.payments_outlined,
                                  message: _query.isEmpty
                                      ? 'No withdrawals yet'.tr
                                      : 'No matching withdrawals'.tr,
                                ),
                              ),
                            ),
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            UIHelper.verticalSpace(10.h),
                        itemBuilder: (_, index) => _SupplierWithdrawalCard(
                          withdrawal: filtered[index],
                        ),
                      ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openRequestSheet,
          tooltip: 'supplier_withdrawal_request'.tr,
          shape: const CircleBorder(),
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 4,
          child: Semantics(
            label: 'supplier_withdrawal_request'.tr,
            button: true,
            child: const Icon(Icons.payments_outlined, size: 24),
          ),
        ),
      ),
    );
  }
}

class _SupplierWithdrawalCard extends StatelessWidget {
  final SupplierWithdrawalModel withdrawal;

  const _SupplierWithdrawalCard({required this.withdrawal});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = withdrawal.statusLabel;
    final key = '${withdrawal.status}_${withdrawal.statusTone}_$status'
        .toLowerCase();
    final statusColor =
        key.contains('paid') ||
            key.contains('approved') ||
            key.contains('success')
        ? successGreen
        : key.contains('reject') ||
              key.contains('cancel') ||
              key.contains('failed')
        ? errorRed
        : warningYellow;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? darkCardBorderColor
              : primaryOrange.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 4.w, color: primaryOrange),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        withdrawal.reference.isEmpty
                            ? withdrawal.id
                            : withdrawal.reference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                UIHelper.verticalSpace(10.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${withdrawal.payoutLabel}${withdrawal.payoutMaskedNumber.isEmpty ? '' : ' (${withdrawal.payoutMaskedNumber})'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ),
                    Text(
                      withdrawal.amount?.formatted ?? '৳0.00',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: primaryOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplierWithdrawalRequestSheet extends StatefulWidget {
  final SupplierWithdrawalOptionsModel options;
  final bool isLoading;
  final VoidCallback onSubmitted;

  const _SupplierWithdrawalRequestSheet({
    required this.options,
    required this.isLoading,
    required this.onSubmitted,
  });

  @override
  State<_SupplierWithdrawalRequestSheet> createState() =>
      _SupplierWithdrawalRequestSheetState();
}

class _SupplierWithdrawalRequestSheetState
    extends State<_SupplierWithdrawalRequestSheet> {
  final TextEditingController _amountController = TextEditingController();
  SupplierPayoutMethodModel? _selectedMethod;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.options.methods.isNotEmpty) {
      _selectedMethod = widget.options.methods.firstWhere(
        (method) => method.isDefault,
        orElse: () => widget.options.methods.first,
      );
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      ToastUtil.showErrorMessage('Please enter a valid withdrawal amount');
      return;
    }
    if (_selectedMethod == null || _selectedMethod!.id.isEmpty) {
      ToastUtil.showErrorMessage('Please select a payout method');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await SupplierWithdrawalApi.instance.requestWithdrawal(
        amount: amount,
        payoutMethodId: _selectedMethod!.id,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ToastUtil.showSuccessMessage(
        'Withdrawal request submitted successfully!',
      );
      widget.onSubmitted();
    } catch (error) {
      if (mounted) setState(() => _isSubmitting = false);
      ToastUtil.showErrorMessage(
        error.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final available = widget.options.availableBalance?.formatted ?? '৳0.00';
    final minimum = widget.options.minimum?.formatted ?? '৳500.00';

    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, bottomInset + 20.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColorsTheme.borderColor(context),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Text(
              'supplier_withdrawal_request'.tr,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(6.h),
            Text(
              'Available: $available  •  Minimum: $minimum',
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
            UIHelper.verticalSpace(16.h),
            Text(
              'Withdrawal amount (BDT)',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(6.h),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColorsTheme.textMainColor(context),
              ),
              decoration: _sheetInputDecoration(context),
            ),
            UIHelper.verticalSpace(14.h),
            _buildPayoutMethodSelector(context),
            UIHelper.verticalSpace(20.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: widget.isLoading || _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  _isSubmitting ? 'Submitting...' : 'Submit request',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayoutMethodSelector(BuildContext context) {
    final methods = widget.options.methods;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Payout destination',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ),
            Semantics(
              label: 'Add payout method',
              child: CircleAvatar(
                radius: 18.r,
                backgroundColor: primaryOrange.withValues(alpha: 0.12),
                child: Icon(
                  Icons.add_rounded,
                  size: 20.sp,
                  color: primaryOrange,
                ),
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(8.h),
        if (methods.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: AppColorsTheme.background(context),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20.sp,
                  color: AppColorsTheme.textMutedColor(context),
                ),
                UIHelper.horizontalSpace(10.w),
                Expanded(
                  child: Text(
                    'No payout methods available',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (var index = 0; index < methods.length; index++) ...[
            if (index > 0) UIHelper.verticalSpace(8.h),
            _buildPayoutMethodCard(context, methods[index]),
          ],
      ],
    );
  }

  Widget _buildPayoutMethodCard(
    BuildContext context,
    SupplierPayoutMethodModel method,
  ) {
    final isSelected = _selectedMethod?.id == method.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = method.label.isNotEmpty ? method.label : method.typeLabel;
    final accountDetail = [
      if (method.typeLabel.isNotEmpty && title != method.typeLabel)
        method.typeLabel,
      if (method.maskedNumber.isNotEmpty) method.maskedNumber,
    ].join('  •  ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () => setState(() => _selectedMethod = method),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryOrange.withValues(alpha: isDark ? 0.14 : 0.07)
                : AppColorsTheme.background(context),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSelected
                  ? primaryOrange
                  : AppColorsTheme.borderColor(context),
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: primaryOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20.sp,
                  color: primaryOrange,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    if (accountDetail.isNotEmpty) ...[
                      UIHelper.verticalSpace(3.h),
                      Text(
                        accountDetail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ],
                    if (method.isDefault) ...[
                      UIHelper.verticalSpace(5.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: successGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'Default',
                          style: TextStyle(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700,
                            color: successGreen,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 21.sp,
                color: isSelected
                    ? primaryOrange
                    : AppColorsTheme.textMutedColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _sheetInputDecoration(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      filled: true,
      fillColor: AppColorsTheme.background(context),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      enabledBorder: border(AppColorsTheme.borderColor(context)),
      focusedBorder: border(primaryOrange, 1.5),
    );
  }
}

class _WithdrawalShimmer extends StatelessWidget {
  const _WithdrawalShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
      itemBuilder: (_, _) => Container(
        height: 112.h,
        decoration: BoxDecoration(
          color: AppColorsTheme.innerCardBg(context),
          borderRadius: BorderRadius.circular(18.r),
        ),
      ),
    );
  }
}
